using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WhatsAppChatApp
{
    public static class DBHelper
    {
        private static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["ChatDB"].ConnectionString; }
        }

        // Check if user exists by phone number
        public static DataTable CheckUserExists(string phone)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "SELECT UserID, Username, Phone, LastLoginDate, CASE WHEN LastLoginDate IS NULL THEN 0 ELSE 1 END AS HasLoggedInBefore FROM Users WHERE Phone = @Phone AND IsActive = 1";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Phone", phone);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        // Create and send OTP
        public static void CreateOTP(string phone, string username = "", string otp = "1234")
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                // Mark old OTPs as used
                string updateQuery = "UPDATE OTPs SET IsUsed = 1 WHERE Phone = @Phone AND IsUsed = 0";
                SqlCommand updateCmd = new SqlCommand(updateQuery, conn);
                updateCmd.Parameters.AddWithValue("@Phone", phone);

                conn.Open();
                updateCmd.ExecuteNonQuery();

                // Insert new OTP
                string insertQuery = "INSERT INTO OTPs (Phone, Username, OTP, ExpiresAt) VALUES (@Phone, @Username, @OTP, DATEADD(MINUTE, 5, GETDATE()))";
                SqlCommand insertCmd = new SqlCommand(insertQuery, conn);
                insertCmd.Parameters.AddWithValue("@Phone", phone);
                insertCmd.Parameters.AddWithValue("@Username", string.IsNullOrEmpty(username) ? DBNull.Value : (object)username);
                insertCmd.Parameters.AddWithValue("@OTP", otp);

                insertCmd.ExecuteNonQuery();
            }
        }

        // Verify OTP
        public static bool VerifyOTP(string phone, string otp, out string username)
        {
            username = "";
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT TOP 1 OTPID, Username FROM OTPs 
                               WHERE Phone = @Phone AND OTP = @OTP AND IsUsed = 0 AND ExpiresAt > GETDATE()
                               ORDER BY OTPID DESC";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@Phone", phone);
                cmd.Parameters.AddWithValue("@OTP", otp);

                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    int otpID = Convert.ToInt32(reader["OTPID"]);
                    username = reader["Username"] != DBNull.Value ? reader["Username"].ToString() : "";
                    reader.Close();

                    // Mark OTP as used
                    string updateQuery = "UPDATE OTPs SET IsUsed = 1, IsVerified = 1 WHERE OTPID = @OTPID";
                    SqlCommand updateCmd = new SqlCommand(updateQuery, conn);
                    updateCmd.Parameters.AddWithValue("@OTPID", otpID);
                    updateCmd.ExecuteNonQuery();

                    return true;
                }

                return false;
            }
        }

        // Register or Login User (WhatsApp Style)
        public static int RegisterOrLoginUser(string phone, string username)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                conn.Open();

                // Check if user exists
                string checkQuery = "SELECT UserID FROM Users WHERE Phone = @Phone";
                SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                checkCmd.Parameters.AddWithValue("@Phone", phone);

                object result = checkCmd.ExecuteScalar();

                if (result == null)
                {
                    // First time user - Register
                    string insertQuery = "INSERT INTO Users (Username, Phone, LastLoginDate) VALUES (@Username, @Phone, GETDATE()); SELECT SCOPE_IDENTITY();";
                    SqlCommand insertCmd = new SqlCommand(insertQuery, conn);
                    insertCmd.Parameters.AddWithValue("@Username", username);
                    insertCmd.Parameters.AddWithValue("@Phone", phone);

                    return Convert.ToInt32(insertCmd.ExecuteScalar());
                }
                else
                {
                    // Existing user - Update last login and username
                    int userID = Convert.ToInt32(result);
                    string updateQuery = "UPDATE Users SET LastLoginDate = GETDATE(), Username = @Username WHERE UserID = @UserID";
                    SqlCommand updateCmd = new SqlCommand(updateQuery, conn);
                    updateCmd.Parameters.AddWithValue("@Username", username);
                    updateCmd.Parameters.AddWithValue("@UserID", userID);
                    updateCmd.ExecuteNonQuery();

                    return userID;
                }
            }
        }

        // Legacy method - kept for compatibility but redirects to new method
        public static int LoginUser(string phone, string username)
        {
            DataTable dt = CheckUserExists(phone);
            if (dt.Rows.Count > 0)
            {
                return Convert.ToInt32(dt.Rows[0]["UserID"]);
            }
            return -1;
        }

        public static void EnsureFavoritesTableExists()
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"
                    IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='UserFavorites' AND xtype='U')
                    CREATE TABLE UserFavorites (
                        UserID INT, 
                        FavoriteUserID INT, 
                        PRIMARY KEY (UserID, FavoriteUserID)
                    )";
                SqlCommand cmd = new SqlCommand(query, conn);
                conn.Open();
                try { cmd.ExecuteNonQuery(); } catch { }
            }
        }

        public static void ToggleFavorite(int userID, int favoriteUserID)
        {
            EnsureFavoritesTableExists();
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string checkQuery = "SELECT COUNT(*) FROM UserFavorites WHERE UserID = @UserID AND FavoriteUserID = @FavID";
                SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                checkCmd.Parameters.AddWithValue("@UserID", userID);
                checkCmd.Parameters.AddWithValue("@FavID", favoriteUserID);
                
                conn.Open();
                int count = Convert.ToInt32(checkCmd.ExecuteScalar());
                
                string query = "";
                if (count > 0)
                    query = "DELETE FROM UserFavorites WHERE UserID = @UserID AND FavoriteUserID = @FavID";
                else
                    query = "INSERT INTO UserFavorites (UserID, FavoriteUserID) VALUES (@UserID, @FavID)";
                    
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);
                cmd.Parameters.AddWithValue("@FavID", favoriteUserID);
                cmd.ExecuteNonQuery();
            }
        }

        public static DataTable GetAllUsers(int excludeUserID = 0)
        {
            EnsureFavoritesTableExists();
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT u.UserID, u.Username, u.Phone, u.CreatedDate, 
                                 CAST(CASE WHEN f.FavoriteUserID IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsFavorite
                                 FROM Users u 
                                 LEFT JOIN UserFavorites f ON u.UserID = f.FavoriteUserID AND f.UserID = @ExcludeID
                                 WHERE u.IsActive = 1";
                
                if (excludeUserID > 0)
                    query += " AND u.UserID != @ExcludeID";

                query += " ORDER BY u.Username";

                SqlCommand cmd = new SqlCommand(query, conn);
                if (excludeUserID > 0)
                    cmd.Parameters.AddWithValue("@ExcludeID", excludeUserID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static DataTable GetMessages(int user1ID, int user2ID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT m.MessageID, m.SenderID, m.ReceiverID, m.MessageText, m.Timestamp, m.IsRead, u.Username AS SenderName
                               FROM Messages m
                               INNER JOIN Users u ON m.SenderID = u.UserID
                               WHERE (m.SenderID = @User1 AND m.ReceiverID = @User2) 
                                  OR (m.SenderID = @User2 AND m.ReceiverID = @User1)
                               ORDER BY m.Timestamp ASC";

                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@User1", user1ID);
                cmd.Parameters.AddWithValue("@User2", user2ID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static void SendMessage(int senderID, int receiverID, string messageText)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "INSERT INTO Messages (SenderID, ReceiverID, MessageText) VALUES (@SenderID, @ReceiverID, @MessageText)";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@SenderID", senderID);
                cmd.Parameters.AddWithValue("@ReceiverID", receiverID);
                cmd.Parameters.AddWithValue("@MessageText", messageText);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static string GetUsername(int userID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "SELECT Username FROM Users WHERE UserID = @UserID";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);

                conn.Open();
                object result = cmd.ExecuteScalar();
                return result != null ? result.ToString() : "";
            }
        }

        public static void MarkMessagesAsRead(int receiverID, int senderID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "UPDATE Messages SET IsRead = 1 WHERE ReceiverID = @ReceiverID AND SenderID = @SenderID AND IsRead = 0";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@ReceiverID", receiverID);
                cmd.Parameters.AddWithValue("@SenderID", senderID);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        // ==========================================
        // GROUP CHAT METHODS
        // ==========================================

        public static int CreateGroup(string groupName, int createdBy, List<int> memberIDs)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                
                // 1. Create the group
                string insertGroupQuery = "INSERT INTO ChatGroups (GroupName, CreatedBy) VALUES (@GroupName, @CreatedBy); SELECT SCOPE_IDENTITY();";
                SqlCommand cmdGroup = new SqlCommand(insertGroupQuery, conn);
                cmdGroup.Parameters.AddWithValue("@GroupName", groupName);
                cmdGroup.Parameters.AddWithValue("@CreatedBy", createdBy);
                
                int groupID = Convert.ToInt32(cmdGroup.ExecuteScalar());

                // 2. Add creator to the group
                if (!memberIDs.Contains(createdBy))
                {
                    memberIDs.Add(createdBy);
                }

                // 3. Add members
                foreach (int userID in memberIDs)
                {
                    string insertMemberQuery = "INSERT INTO GroupMembers (GroupID, UserID) VALUES (@GroupID, @UserID)";
                    SqlCommand cmdMember = new SqlCommand(insertMemberQuery, conn);
                    cmdMember.Parameters.AddWithValue("@GroupID", groupID);
                    cmdMember.Parameters.AddWithValue("@UserID", userID);
                    cmdMember.ExecuteNonQuery();
                }

                return groupID;
            }
        }

        public static DataTable GetGroupsForUser(int userID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT g.GroupID, g.GroupName 
                               FROM ChatGroups g
                               INNER JOIN GroupMembers gm ON g.GroupID = gm.GroupID
                               WHERE gm.UserID = @UserID
                               ORDER BY g.GroupName";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
            }
        }

        public static DataTable GetGroupMessages(int groupID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT m.MessageID, m.SenderID, u.Username AS SenderName, m.MessageText, m.Timestamp, m.IsRead 
                               FROM Messages m
                               INNER JOIN Users u ON m.SenderID = u.UserID
                               WHERE m.GroupID = @GroupID
                               ORDER BY m.Timestamp ASC";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@GroupID", groupID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        public static void SendGroupMessage(int senderID, int groupID, string messageText)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                // ReceiverID is NULL for group messages
                string query = "INSERT INTO Messages (SenderID, ReceiverID, GroupID, MessageText) VALUES (@SenderID, NULL, @GroupID, @MessageText)";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@SenderID", senderID);
                cmd.Parameters.AddWithValue("@GroupID", groupID);
                cmd.Parameters.AddWithValue("@MessageText", messageText);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static string GetGroupName(int groupID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "SELECT GroupName FROM ChatGroups WHERE GroupID = @GroupID";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@GroupID", groupID);

                conn.Open();
                object result = cmd.ExecuteScalar();
                return result != null ? result.ToString() : "Unknown Group";
            }
        }

        // ==========================================
        // PROFILE DETAILS METHODS
        // ==========================================

        public static DataRow GetUserDetails(int userID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = "SELECT Username, Phone, CreatedDate, LastLoginDate FROM Users WHERE UserID = @UserID";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@UserID", userID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                if (dt.Rows.Count > 0)
                    return dt.Rows[0];
                return null;
            }
        }

        public static DataTable GetGroupMembersDetails(int groupID)
        {
            using (SqlConnection conn = new SqlConnection(ConnectionString))
            {
                string query = @"SELECT u.Username, u.Phone 
                                 FROM Users u 
                                 INNER JOIN GroupMembers gm ON u.UserID = gm.UserID 
                                 WHERE gm.GroupID = @GroupID
                                 ORDER BY u.Username";
                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@GroupID", groupID);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        // ==========================================
        // AUTHENTICATION METHODS
        // ==========================================

        public static bool CheckAndRestoreSession()
        {
            var context = System.Web.HttpContext.Current;
            if (context.Session["CurrentUserID"] != null)
            {
                return true;
            }

            var authCookie = context.Request.Cookies["ChatAppAuth"];
            if (authCookie != null && authCookie["UserID"] != null)
            {
                context.Session["CurrentUserID"] = authCookie["UserID"];
                context.Session["CurrentUsername"] = authCookie["Username"];
                return true;
            }

            return false;
        }

        public static void SetAuthCookie(int userID, string username)
        {
            var context = System.Web.HttpContext.Current;
            System.Web.HttpCookie authCookie = new System.Web.HttpCookie("ChatAppAuth");
            authCookie["UserID"] = userID.ToString();
            authCookie["Username"] = username;
            authCookie.Expires = DateTime.Now.AddDays(30);
            context.Response.Cookies.Add(authCookie);
        }

        public static void ClearAuthCookie()
        {
            var context = System.Web.HttpContext.Current;
            if (context.Request.Cookies["ChatAppAuth"] != null)
            {
                System.Web.HttpCookie authCookie = new System.Web.HttpCookie("ChatAppAuth");
                authCookie.Expires = DateTime.Now.AddDays(-1);
                context.Response.Cookies.Add(authCookie);
            }
        }
    }
}

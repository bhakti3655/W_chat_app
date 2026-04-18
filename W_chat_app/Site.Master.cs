using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WhatsAppChatApp
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!DBHelper.CheckAndRestoreSession())
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUsersList();
                LoadGroupsList();
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
            string username = DBHelper.GetUsername(currentUserID);
            if (lblProfileUserName != null)
            {
                lblProfileUserName.Text = username;
            }

            if (lblProfileBio != null)
            {
                lblProfileBio.Text = Session["UserBio"] != null ? Session["UserBio"].ToString() : "Available";
            }
            
            string imagePath = "~/ProfilePics/" + currentUserID + ".jpg";
            if (System.IO.File.Exists(Server.MapPath(imagePath)))
            {
                if (imgProfile != null)
                {
                    imgProfile.ImageUrl = imagePath + "?t=" + DateTime.Now.Ticks;
                }
            }
            else
            {
                if (imgProfile != null)
                {
                    imgProfile.ImageUrl = "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
                }
            }
        }

        protected void btnUploadImage_Click(object sender, EventArgs e)
        {
            if (fuProfileImage.HasFile)
            {
                try
                {
                    int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
                    string folderPath = Server.MapPath("~/ProfilePics/");
                    if (!System.IO.Directory.Exists(folderPath))
                    {
                        System.IO.Directory.CreateDirectory(folderPath);
                    }
                    string extension = System.IO.Path.GetExtension(fuProfileImage.FileName).ToLower();
                    if (extension == ".jpg" || extension == ".jpeg" || extension == ".png")
                    {
                        string savePath = folderPath + currentUserID + ".jpg";
                        fuProfileImage.SaveAs(savePath);
                        LoadProfile();
                        ScriptManager.RegisterStartupScript(this, GetType(), "OpenProfile", "setTimeout(function() { toggleProfileSidebar(); }, 100);", true);
                    }
                }
                catch (Exception ex)
                {
                    // Handle appropriately
                }
            }
        }

        protected void btnEditProfileName_Click(object sender, EventArgs e)
        {
            pnlViewUserName.Visible = false;
            pnlEditUserName.Visible = true;
            txtEditUserName.Text = lblProfileUserName.Text;
            upProfileName.Update();
            ScriptManager.RegisterStartupScript(this, GetType(), "OpenProfile", "setTimeout(function() { document.getElementById('profileSidebar').classList.add('show'); }, 100);", true);
        }

        protected void btnSaveProfileName_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrWhiteSpace(txtEditUserName.Text))
            {
                string newName = txtEditUserName.Text.Trim();
                int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
                
                using (System.Data.SqlClient.SqlConnection conn = new System.Data.SqlClient.SqlConnection(System.Configuration.ConfigurationManager.ConnectionStrings["ChatDB"].ConnectionString))
                {
                    string query = "UPDATE Users SET Username = @Username WHERE UserID = @UserID";
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@Username", newName);
                    cmd.Parameters.AddWithValue("@UserID", currentUserID);
                    
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                Session["CurrentUsername"] = newName;
                lblProfileUserName.Text = newName;
            }

            pnlViewUserName.Visible = true;
            pnlEditUserName.Visible = false;
            upProfileName.Update();
            ScriptManager.RegisterStartupScript(this, GetType(), "OpenProfile", "setTimeout(function() { document.getElementById('profileSidebar').classList.add('show'); }, 100);", true);
        }

        protected void btnEditProfileBio_Click(object sender, EventArgs e)
        {
            pnlViewBio.Visible = false;
            pnlEditBio.Visible = true;
            txtEditBio.Text = lblProfileBio.Text;
            upProfileBio.Update();
            ScriptManager.RegisterStartupScript(this, GetType(), "OpenBio", "setTimeout(function() { document.getElementById('profileSidebar').classList.add('show'); }, 100);", true);
        }

        protected void btnSaveProfileBio_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrWhiteSpace(txtEditBio.Text))
            {
                string newBio = txtEditBio.Text.Trim();
                Session["UserBio"] = newBio;
                lblProfileBio.Text = newBio;
            }

            pnlViewBio.Visible = true;
            pnlEditBio.Visible = false;
            upProfileBio.Update();
            ScriptManager.RegisterStartupScript(this, GetType(), "OpenBio", "setTimeout(function() { document.getElementById('profileSidebar').classList.add('show'); }, 100);", true);
        }

        private void LoadUsersList()
        {
            int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
            DataTable dt = DBHelper.GetAllUsers(currentUserID);
            
            if (dt.Rows.Count > 0)
            {
                if (rptUsers != null)
                {
                    rptUsers.DataSource = dt;
                    rptUsers.DataBind();
                }
                
                if (pnlNoUsers != null) 
                {
                    pnlNoUsers.Visible = false;
                }
            }
            else
            {
                if (pnlNoUsers != null)
                {
                    pnlNoUsers.Visible = true;
                }
            }

            BindGroupMembers();
        }

        private void BindGroupMembers()
        {
            int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
            DataTable dt = DBHelper.GetAllUsers(currentUserID);
            
            if (rptGroupMembers != null)
            {
                rptGroupMembers.DataSource = dt;
                rptGroupMembers.DataBind();
            }
        }

        private void LoadGroupsList()
        {
            int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
            DataTable dt = DBHelper.GetGroupsForUser(currentUserID);
            
            if (dt.Rows.Count > 0)
            {
                if (rptGroups != null)
                {
                    rptGroups.DataSource = dt;
                    rptGroups.DataBind();
                }
            }
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ToggleFav")
            {
                int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
                int favUserID = Convert.ToInt32(e.CommandArgument);
                DBHelper.ToggleFavorite(currentUserID, favUserID);
                LoadUsersList();
                if (upSidebar != null)
                {
                    upSidebar.Update();
                }
            }
        }

        protected void btnCreateGroup_Click(object sender, EventArgs e)
        {
            string groupName = txtGroupName.Text.Trim();
            if (!string.IsNullOrEmpty(groupName))
            {
                int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
                System.Collections.Generic.List<int> memberIDs = new System.Collections.Generic.List<int>();
                
                // Get selected values from the form collection
                string selectedMembers = Request.Form["selectedMembers"];
                if (!string.IsNullOrEmpty(selectedMembers))
                {
                    string[] ids = selectedMembers.Split(',');
                    foreach (string id in ids)
                    {
                        if (int.TryParse(id, out int parsedId))
                        {
                            memberIDs.Add(parsedId);
                        }
                    }
                }
                
                // Call DBHelper to create group
                DBHelper.CreateGroup(groupName, currentUserID, memberIDs);
                
                // Refresh list
                LoadGroupsList();
                txtGroupName.Text = "";
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            DBHelper.ClearAuthCookie();
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }
    }
}

using System;
using System.Data;
using System.Web.UI;

namespace WhatsAppChatApp
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (DBHelper.CheckAndRestoreSession())
                {
                    Response.Redirect("Dashboard.aspx");
                }
                lblMessage.Visible = false;
                lblOTPMessage.Visible = false;
            }
        }

        protected void btnSendOTP_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = txtPhone.Text.Trim();
                string username = txtUsername.Text.Trim();

                // Check if user exists in database
                DataTable dt = DBHelper.CheckUserExists(phone);

                if (dt.Rows.Count > 0)
                {
                    // User exists in database
                    bool hasLoggedInBefore = Convert.ToBoolean(dt.Rows[0]["HasLoggedInBefore"]);

                    if (hasLoggedInBefore)
                    {
                        // Returning user - Direct login, NO OTP required
                        int userID = Convert.ToInt32(dt.Rows[0]["UserID"]);

                        // Update last login and username if changed
                        int loginUserID = DBHelper.RegisterOrLoginUser(phone, username);

                        Session["CurrentUserID"] = loginUserID;
                        Session["CurrentUsername"] = username;
                        
                        DBHelper.SetAuthCookie(loginUserID, username);
                        
                        Response.Redirect("Dashboard.aspx");
                        return;
                    }
                    else
                    {
                        // User exists but never logged in before - Send OTP for first-time verification
                        Session["TempPhone"] = phone;
                        Session["TempUsername"] = username;
                        
                        DBHelper.CreateOTP(phone, username, "1234");

                        pnlPhoneInput.Visible = false;
                        pnlOTPInput.Visible = true;
                        lblPhoneDisplay.Text = phone;

                        lblOTPMessage.Visible = true;
                        lblOTPMessage.CssClass = "alert alert-success";
                        lblOTPMessage.Text = "<i class='fas fa-check-circle'></i> OTP sent! (Use: 1234)";
                    }
                }
                else
                {
                    // User does NOT exist in database - Show info message
                    lblMessage.Visible = true;
                    lblMessage.CssClass = "alert alert-info";
                    lblMessage.Text = "<i class='fas fa-info-circle'></i> Phone number not registered. Please <a href='Register.aspx'>register here</a>.";
                }
            }
            catch (Exception ex)
            {
                lblMessage.Visible = true;
                lblMessage.CssClass = "alert alert-danger";
                lblMessage.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnVerifyOTP_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = Session["TempPhone"].ToString();
                string username = Session["TempUsername"].ToString();
                string otp = txtOTP.Text.Trim();

                string otpUsername = "";
                if (DBHelper.VerifyOTP(phone, otp, out otpUsername))
                {
                    // OTP verified - Login user
                    int userID = DBHelper.RegisterOrLoginUser(phone, username);

                    if (userID > 0)
                    {
                        Session["CurrentUserID"] = userID;
                        Session["CurrentUsername"] = username;
                        
                        DBHelper.SetAuthCookie(userID, username);

                        // Clear temp session
                        Session.Remove("TempPhone");
                        Session.Remove("TempUsername");

                        Response.Redirect("Dashboard.aspx");
                    }
                    else
                    {
                        lblOTPMessage.Visible = true;
                        lblOTPMessage.CssClass = "alert alert-danger";
                        lblOTPMessage.Text = "<i class='fas fa-exclamation-circle'></i> Login failed. Please try again.";
                    }
                }
                else
                {
                    lblOTPMessage.Visible = true;
                    lblOTPMessage.CssClass = "alert alert-danger";
                    lblOTPMessage.Text = "<i class='fas fa-times-circle'></i> Invalid or expired OTP. Please try again.";
                }
            }
            catch (Exception ex)
            {
                lblOTPMessage.Visible = true;
                lblOTPMessage.CssClass = "alert alert-danger";
                lblOTPMessage.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnResendOTP_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = Session["TempPhone"].ToString();
                string username = Session["TempUsername"].ToString();
                
                DBHelper.CreateOTP(phone, username, "1234");

                lblOTPMessage.Visible = true;
                lblOTPMessage.CssClass = "alert alert-info";
                lblOTPMessage.Text = "<i class='fas fa-redo'></i> OTP resent! (Use: 1234)";
            }
            catch (Exception ex)
            {
                lblOTPMessage.Visible = true;
                lblOTPMessage.CssClass = "alert alert-danger";
                lblOTPMessage.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnBackToPhone_Click(object sender, EventArgs e)
        {
            pnlOTPInput.Visible = false;
            pnlPhoneInput.Visible = true;
            lblMessage.Visible = false;
            lblOTPMessage.Visible = false;
            txtOTP.Text = "";
        }
    }
}

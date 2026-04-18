using System;
using System.Data;
using System.Web.UI;

namespace WhatsAppChatApp
{
    public partial class Register : System.Web.UI.Page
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
                lblMessageOTP.Visible = false;
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = txtPhone.Text.Trim();
                string username = txtUsername.Text.Trim();

                // Check if user already exists
                DataTable dt = DBHelper.CheckUserExists(phone);

                if (dt.Rows.Count > 0)
                {
                    // User already exists
                    lblMessage.Visible = true;
                    lblMessage.CssClass = "alert alert-danger";
                    lblMessage.Text = "<i class='fas fa-exclamation-circle'></i> Phone number already registered. Please login instead.";
                    return;
                }

                // New user - Store in session and send OTP
                Session["TempUsername"] = username;
                Session["TempPhone"] = phone;

                // Create OTP
                DBHelper.CreateOTP(phone, username, "1234");

                // Show OTP panel
                pnlRegister.Visible = false;
                pnlOTP.Visible = true;
                lblPhoneDisplay.Text = phone;

                lblMessageOTP.Visible = true;
                lblMessageOTP.CssClass = "alert alert-success";
                lblMessageOTP.Text = "<i class='fas fa-check-circle'></i> OTP sent! (Use: 1234)";
            }
            catch (Exception ex)
            {
                lblMessage.Visible = true;
                lblMessage.CssClass = "alert alert-danger";
                lblMessage.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnVerify_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = Session["TempPhone"].ToString();
                string username = Session["TempUsername"].ToString();
                string otp = txtOTP.Text.Trim();

                string otpUsername = "";
                if (DBHelper.VerifyOTP(phone, otp, out otpUsername))
                {
                    // OTP verified - Register user
                    int userID = DBHelper.RegisterOrLoginUser(phone, username);

                    if (userID > 0)
                    {
                        // Clear temp session
                        Session.Remove("TempUsername");
                        Session.Remove("TempPhone");

                        // Set current user session
                        Session["CurrentUserID"] = userID;
                        Session["CurrentUsername"] = username;
                        
                        DBHelper.SetAuthCookie(userID, username);

                        // Redirect to dashboard
                        Response.Write(@"
                            <script>
                                alert('? Registration successful! Welcome to WhatsApp Chat.');
                                window.location.href = 'Dashboard.aspx';
                            </script>
                        ");
                    }
                    else
                    {
                        lblMessageOTP.Visible = true;
                        lblMessageOTP.CssClass = "alert alert-danger";
                        lblMessageOTP.Text = "<i class='fas fa-exclamation-circle'></i> Registration failed. Please try again.";
                    }
                }
                else
                {
                    lblMessageOTP.Visible = true;
                    lblMessageOTP.CssClass = "alert alert-danger";
                    lblMessageOTP.Text = "<i class='fas fa-times-circle'></i> Invalid or expired OTP. Please try again.";
                }
            }
            catch (Exception ex)
            {
                lblMessageOTP.Visible = true;
                lblMessageOTP.CssClass = "alert alert-danger";
                lblMessageOTP.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnResend_Click(object sender, EventArgs e)
        {
            try
            {
                string phone = Session["TempPhone"].ToString();
                string username = Session["TempUsername"].ToString();
                
                DBHelper.CreateOTP(phone, username, "1234");

                lblMessageOTP.Visible = true;
                lblMessageOTP.CssClass = "alert alert-info";
            }
            catch (Exception ex)
            {
                lblMessageOTP.Visible = true;
                lblMessageOTP.CssClass = "alert alert-danger";
                lblMessageOTP.Text = "<i class='fas fa-exclamation-triangle'></i> Error: " + ex.Message;
            }
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            pnlOTP.Visible = false;
            pnlRegister.Visible = true;
            lblMessage.Visible = false;
            lblMessageOTP.Visible = false;
            txtOTP.Text = "";
        }
    }
}

using System;

namespace WhatsAppChatApp
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Always redirect to Login page (no more separate registration)
            if (DBHelper.CheckAndRestoreSession())
            {
                Response.Redirect("Dashboard.aspx");
            }
            else
            {
                Response.Redirect("Login.aspx");
            }
        }
    }
}

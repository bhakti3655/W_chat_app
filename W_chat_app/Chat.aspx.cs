using System;
using System.Data;
using System.Web.UI;

namespace WhatsAppChatApp
{
    public partial class Chat : System.Web.UI.Page
    {
        private bool IsGroupChat
        {
            get
            {
                if (ViewState["IsGroupChat"] != null)
                    return (bool)ViewState["IsGroupChat"];
                return false;
            }
            set { ViewState["IsGroupChat"] = value; }
        }

        private int ChatTargetID
        {
            get
            {
                if (ViewState["ChatTargetID"] != null)
                    return (int)ViewState["ChatTargetID"];
                return 0;
            }
            set { ViewState["ChatTargetID"] = value; }
        }

        private int LastMessageCount
        {
            get
            {
                if (ViewState["LastMessageCount"] != null)
                    return (int)ViewState["LastMessageCount"];
                return 0;
            }
            set { ViewState["LastMessageCount"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!DBHelper.CheckAndRestoreSession())
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["to"] != null)
                {
                    IsGroupChat = false;
                    ChatTargetID = Convert.ToInt32(Request.QueryString["to"]);
                    LoadReceiverInfo();
                    LoadMessages();
                }
                else if (Request.QueryString["group"] != null)
                {
                    IsGroupChat = true;
                    ChatTargetID = Convert.ToInt32(Request.QueryString["group"]);
                    LoadReceiverInfo();
                    LoadMessages();
                }
                else
                {
                    Response.Redirect("Dashboard.aspx");
                }
            }
            else
            {
                if (Request.QueryString["to"] != null)
                {
                    ChatTargetID = Convert.ToInt32(Request.QueryString["to"]);
                    IsGroupChat = false;
                }
                else if (Request.QueryString["group"] != null)
                {
                    ChatTargetID = Convert.ToInt32(Request.QueryString["group"]);
                    IsGroupChat = true;
                }
            }
        }

        private void LoadReceiverInfo()
        {
            if (IsGroupChat)
            {
                string groupName = DBHelper.GetGroupName(ChatTargetID);
                lblReceiverName.Text = groupName;
                lblReceiverInitial.Text = "<i class='fas fa-users'></i>";

                // Load group profile info
                lblProfileInitial.Text = "<i class='fas fa-users'></i>";
                lblProfileName.Text = groupName;
                pnlSingleUserProfile.Visible = false;
                pnlGroupProfile.Visible = true;

                DataTable memberDt = DBHelper.GetGroupMembersDetails(ChatTargetID);
                rptProfileMembers.DataSource = memberDt;
                rptProfileMembers.DataBind();
            }
            else
            {
                string receiverName = DBHelper.GetUsername(ChatTargetID);
                lblReceiverName.Text = receiverName;
                lblReceiverInitial.Text = receiverName.Substring(0, 1).ToUpper();

                // Load single user profile info
                lblProfileInitial.Text = receiverName.Substring(0, 1).ToUpper();
                lblProfileName.Text = receiverName;
                pnlSingleUserProfile.Visible = true;
                pnlGroupProfile.Visible = false;

                DataRow userRow = DBHelper.GetUserDetails(ChatTargetID);
                if (userRow != null)
                {
                    lblProfilePhone.Text = userRow["Phone"].ToString();
                }
            }
        }

        private void LoadMessages()
        {
            int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
            DataTable dt;

            if (IsGroupChat)
            {
                dt = DBHelper.GetGroupMessages(ChatTargetID);
            }
            else
            {
                dt = DBHelper.GetMessages(currentUserID, ChatTargetID);
            }
            
            // Only update if message count changed
            if (dt.Rows.Count != LastMessageCount)
            {
                LastMessageCount = dt.Rows.Count;
                
                if (dt.Rows.Count > 0)
                {
                    rptMessages.DataSource = dt;
                    rptMessages.DataBind();
                    pnlNoMessages.Visible = false;
                }
                else
                {
                    pnlNoMessages.Visible = true;
                }
            }

            if (!IsGroupChat)
            {
                DBHelper.MarkMessagesAsRead(currentUserID, ChatTargetID);
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrWhiteSpace(txtMessage.Text))
            {
                int currentUserID = Convert.ToInt32(Session["CurrentUserID"]);
                string messageText = txtMessage.Text.Trim();

                if (IsGroupChat)
                {
                    DBHelper.SendGroupMessage(currentUserID, ChatTargetID, messageText);
                }
                else
                {
                    DBHelper.SendMessage(currentUserID, ChatTargetID, messageText);
                }

                txtMessage.Text = "";
                
                // Force update after sending
                LastMessageCount = 0;
                LoadMessages();
                UpdatePanel1.Update();
            }
        }

        protected void Timer1_Tick(object sender, EventArgs e)
        {
            LoadMessages();
        }






    }
}

<%@ Page Title="Chat" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Chat.aspx.cs" Inherits="WhatsAppChatApp.Chat" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        html, body {
            height: 100%;
            margin: 0;
            overflow: hidden;
        }
        
        .chat-container {
            display: flex;
            flex-direction: column;
            height: 100vh;
            overflow: hidden;
            position: relative;
        }
        
        .chat-header {
            background: linear-gradient(135deg, #ededed 0%, #f0f0f0 100%);
            padding: 15px 20px;
            border-bottom: 1px solid #d1d1d1;
            display: flex;
            align-items: center;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1);
            flex-shrink: 0;
            z-index: 10;
            position: relative;
            height: 75px;
        }
        
        .chat-user-avatar {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background: linear-gradient(135deg, #9c2df2 0%, #4467e2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 700;
            flex-shrink: 0;
            font-size: 18px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.15);
        }
        
        .chat-user-info {
            margin-left: 15px;
            flex: 1;
        }
        
        .chat-user-name {
            font-weight: 600;
            font-size: 16px;
            color: #000;
        }
        
        .chat-user-status {
            font-size: 13px;
            color: #667781;
        }

        .chat-header-info {
            display: flex;
            align-items: center;
            cursor: pointer;
            flex: 1;
            padding: 5px;
            border-radius: 8px;
            transition: background 0.2s ease;
        }

        .chat-header-info:hover {
            background: rgba(0,0,0,0.05);
        }

        .chat-header-actions {
            display: flex;
            gap: 15px;
            margin-right: 10px;
        }

        .chat-action-btn {
            background: none;
            border: none;
            color: #667eea;
            font-size: 20px;
            cursor: pointer;
            transition: all 0.2s ease;
            padding: 8px;
            border-radius: 50%;
        }

        .chat-action-btn:hover {
            background: rgba(102, 126, 234, 0.1);
            color: #764ba2;
            transform: scale(1.1);
        }
        
        .chat-messages-wrapper {
            flex: 1;
            overflow: hidden;
            position: relative;
            background-color: #e5ddd5;
            min-height: 0;
            height: calc(100vh - 75px - 80px);
        }
        
        .chat-messages-container {
            height: 100%;
            overflow-y: scroll !important;
            overflow-x: hidden;
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #e5ddd5;
            background-image: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100"><rect fill="%23e5ddd5" width="100" height="100"/><path fill="%23d9d9d9" fill-opacity="0.3" d="M0 0h50v50H0z"/></svg>');
            -webkit-overflow-scrolling: touch;
            scroll-behavior: smooth;
        }
        
        .chat-messages {
            padding: 20px;
            min-height: 100%;
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
        }
        
        .chat-messages-container::-webkit-scrollbar {
            width: 10px;
        }
        
        .chat-messages-container::-webkit-scrollbar-track {
            background: rgba(0,0,0,0.05);
        }
        
        .chat-messages-container::-webkit-scrollbar-thumb {
            background: rgba(0,0,0,0.2);
            border-radius: 5px;
        }
        
        .chat-messages-container::-webkit-scrollbar-thumb:hover {
            background: rgba(0,0,0,0.3);
        }
        
        .chat-messages-container {
            scrollbar-width: thin;
            scrollbar-color: rgba(0,0,0,0.2) rgba(0,0,0,0.05);
        }
        
        .message-wrapper {
            display: flex;
            margin-bottom: 12px;
            clear: both;
            opacity: 1;
        }
        
        .message-wrapper.sent {
            justify-content: flex-end;
        }
        
        .message-wrapper.received {
            justify-content: flex-start;
        }
        
        .message-bubble {
            max-width: 65%;
            padding: 8px 12px 20px 12px;
            border-radius: 8px;
            word-wrap: break-word;
            word-break: break-word;
            position: relative;
            box-shadow: 0 1px 2px rgba(0,0,0,0.1);
        }
        
        .message-bubble.sent {
            background: #dcf8c6;
            border-bottom-right-radius: 0;
            padding-right: 60px; /* Add space for the timestamp on the right */
        }
        
        .message-bubble.received {
            background: #ffffff;
            border-bottom-left-radius: 0;
            padding-right: 40px; /* Add space for the timestamp on the right */
        }
        
        .message-text {
            margin-bottom: 2px;
            color: #303030;
            font-size: 14px;
            line-height: 1.5;
            white-space: pre-wrap;
        }
        
        .message-time {
            position: absolute;
            bottom: 4px;
            right: 8px;
            font-size: 11px;
            color: #667781;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .read-receipt {
            font-size: 10px;
        }

        .read-receipt.read {
            color: #34b7f1; /* WhatsApp blue double tick color */
        }
        
        .message-input-area {
            background: #f0f0f0;
            padding: 12px 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            box-shadow: 0 -1px 3px rgba(0,0,0,0.05);
            flex-shrink: 0;
            z-index: 10;
            position: relative;
            height: 80px;
        }
        
        .message-input-area .form-control {
            flex: 1;
            border-radius: 25px;
            border: none;
            padding: 12px 20px;
            font-size: 15px;
            background: white;
            max-height: 120px;
            resize: none;
        }
        
        .message-input-area .form-control:focus {
            outline: none;
            box-shadow: 0 0 0 2px rgba(37, 211, 102, 0.2);
        }
        
        .btn-send {
            background: linear-gradient(135deg, #9c2df2 0%, #4467e2 100%);
            color: white;
            border: none;
            width: 48px;
            height: 48px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 2px 8px rgba(37, 211, 102, 0.3);
            flex-shrink: 0;
        }
        
        .btn-send:hover {
            transform: scale(1.1);
            box-shadow: 0 4px 12px rgba(37, 211, 102, 0.4);
        }
        
        .btn-send:active {
            transform: scale(0.95);
        }
        
        .no-messages {
            text-align: center;
            padding: 50px 20px;
            color: #999;
        }
        
        .no-messages i {
            font-size: 60px;
            color: #ddd;
            margin-bottom: 15px;
            display: block;
        }
        
        .no-messages p {
            font-size: 16px;
            margin: 0;
        }

        /* Prevent flicker during UpdatePanel refresh */
        .UpdateProgress {
            display: none;
        }
        
        /* Prevent content flash during update */
        #UpdatePanel1 {
            backface-visibility: hidden;
            -webkit-backface-visibility: hidden;
            transform: translateZ(0);
            -webkit-transform: translateZ(0);
        }

        @media (max-width: 768px) {
            .chat-messages-wrapper {
                height: calc(100vh - 65px - 70px);
            }
            
            .chat-header {
                padding: 12px 15px;
                height: 65px;
            }
            
            .message-input-area {
                padding: 10px 15px;
                height: 70px;
            }
            
            .message-bubble {
                max-width: 80%;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="chat-container">
        <div class="chat-header">
            <div class="chat-header-info" data-bs-toggle="modal" data-bs-target="#profileModal">
                <div class="chat-user-avatar">
                    <asp:Label ID="lblReceiverInitial" runat="server" />
                </div>
                <div class="chat-user-info">
                    <div class="chat-user-name">
                        <asp:Label ID="lblReceiverName" runat="server" />
                    </div>
                    <div class="chat-user-status">
                        <i class="fas fa-circle" style="font-size: 8px; color: #25D366;"></i> Online <small class="text-muted ms-2">(Click for info)</small>
                    </div>
                </div>
            </div>
            <div class="chat-header-actions">
                <button type="button" class="chat-action-btn" onclick="startCall('audio')" title="Voice Call">
                    <i class="fas fa-phone-alt"></i>
                </button>
                <button type="button" class="chat-action-btn" onclick="startCall('video')" title="Video Call">
                    <i class="fas fa-video"></i>
                </button>
            </div>
        </div>

        <div class="chat-messages-wrapper">
            <asp:UpdatePanel ID="UpdatePanel1" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="false" RenderMode="Inline">
                <ContentTemplate>
                    <div class="chat-messages-container" id="chatMessagesContainer">
                        <div class="chat-messages" id="chatMessages">
                            <asp:Repeater ID="rptMessages" runat="server">
                                <ItemTemplate>
                                    <div class='message-wrapper <%# Convert.ToInt32(Eval("SenderID")) == Convert.ToInt32(Session["CurrentUserID"]) ? "sent" : "received" %>'>
                                        <div class='message-bubble <%# Convert.ToInt32(Eval("SenderID")) == Convert.ToInt32(Session["CurrentUserID"]) ? "sent" : "received" %>'>
                                            <%# Convert.ToInt32(Eval("SenderID")) != Convert.ToInt32(Session["CurrentUserID"]) && Request.QueryString["group"] != null ? "<div style='font-size: 11px; font-weight: bold; color: #9c2df2; margin-bottom: 3px;'>" + Eval("SenderName") + "</div>" : "" %>
                                            <div class="message-text"><%# Server.HtmlEncode(Eval("MessageText").ToString()) %></div>
                                            <div class="message-time">
                                                <%# Convert.ToDateTime(Eval("Timestamp")).ToString("HH:mm") %>
                                                <%# Convert.ToInt32(Eval("SenderID")) == Convert.ToInt32(Session["CurrentUserID"]) ? 
                                                    (Convert.ToBoolean(Eval("IsRead")) ? "<i class='fas fa-check-double read-receipt read'></i>" : "<i class='fas fa-check read-receipt'></i>") : "" %>
                                            </div>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                            <asp:Panel ID="pnlNoMessages" runat="server" Visible="false" CssClass="no-messages">
                                <i class="fas fa-comments"></i>
                                <p>No messages yet. Start the conversation!</p>
                            </asp:Panel>
                        </div>
                    </div>
                    <asp:Timer ID="Timer1" runat="server" Interval="5000" OnTick="Timer1_Tick" />
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="Timer1" EventName="Tick" />
                </Triggers>
            </asp:UpdatePanel>
        </div>

        <div class="message-input-area">
            <asp:TextBox ID="txtMessage" runat="server" CssClass="form-control" placeholder="Type a message..." 
                MaxLength="500" onkeydown="return checkEnter(event);"></asp:TextBox>
            <button type="button" class="btn-send" onclick="sendMessage(); return false;">
                <i class="fas fa-paper-plane"></i>
            </button>
            <asp:Button ID="btnSend" runat="server" OnClick="btnSend_Click" style="display:none;" />
        </div>
    </div>

    <!-- Profile Info Modal -->
    <div class="modal fade" id="profileModal" tabindex="-1" aria-labelledby="profileModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-sm modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header border-0 pb-0">
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center pt-0">
                    <div class="chat-user-avatar border border-3 border-white shadow-sm mx-auto mb-3" style="width: 80px; height: 80px; font-size: 32px;">
                        <asp:Label ID="lblProfileInitial" runat="server" />
                    </div>
                    <h4 class="mb-1"><asp:Label ID="lblProfileName" runat="server" /></h4>
                    
                    <asp:Panel ID="pnlSingleUserProfile" runat="server" Visible="true">
                        <p class="text-muted mb-3"><i class="fas fa-phone me-2"></i><asp:Label ID="lblProfilePhone" runat="server" /></p>
                        <hr />
                        <div class="d-flex justify-content-center gap-3">
                            <button type="button" class="btn btn-outline-primary rounded-circle p-3" onclick="startCall('audio')" title="Voice Call">
                                <i class="fas fa-phone-alt"></i>
                            </button>
                            <button type="button" class="btn btn-outline-primary rounded-circle p-3" onclick="startCall('video')" title="Video Call">
                                <i class="fas fa-video"></i>
                            </button>
                        </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlGroupProfile" runat="server" Visible="false">
                        <p class="text-muted mb-2"><i class="fas fa-users me-2"></i>Group Chat</p>
                        <hr />
                        <h6 class="text-start mb-3 text-muted">Group Members</h6>
                        <div class="text-start" style="max-height: 200px; overflow-y: auto;">
                            <asp:Repeater ID="rptProfileMembers" runat="server">
                                <ItemTemplate>
                                    <div class="d-flex align-items-center mb-2">
                                        <div class="chat-user-avatar me-2" style="width: 30px; height: 30px; font-size: 14px;">
                                            <%# Eval("Username").ToString().Substring(0, 1).ToUpper() %>
                                        </div>
                                        <div>
                                            <div class="fw-bold" style="font-size: 14px;"><%# Eval("Username") %></div>
                                            <div class="text-muted" style="font-size: 11px;"><%# Eval("Phone") %></div>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                    </asp:Panel>
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        var lastScrollHeight = 0;
        var lastScrollTop = 0;
        var wasAtBottom = true;
        var isUserScrolling = false;
        var scrollTimeout = null;


        function sendMessage() {
            var txtMessage = document.getElementById('<%= txtMessage.ClientID %>');
            if (txtMessage && txtMessage.value.trim() !== '') {
                wasAtBottom = true;
                document.getElementById('<%= btnSend.ClientID %>').click();
            }
        }

        function checkEnter(event) {
            if (event.keyCode === 13 && !event.shiftKey) {
                event.preventDefault();
                sendMessage();
                return false;
            }
            return true;
        }

        function scrollToBottom(force) {
            var container = document.getElementById('chatMessagesContainer');
            if (container) {
                var shouldScroll = force || wasAtBottom;
                
                if (shouldScroll && !isUserScrolling) {
                    requestAnimationFrame(function() {
                        container.scrollTop = container.scrollHeight;
                        lastScrollTop = container.scrollTop;
                    });
                }
                
                lastScrollHeight = container.scrollHeight;
            }
        }

        function setupScrollMonitoring() {
            var container = document.getElementById('chatMessagesContainer');
            if (container) {
                container.addEventListener('scroll', function() {
                    if (scrollTimeout) {
                        clearTimeout(scrollTimeout);
                    }
                    
                    isUserScrolling = true;
                    
                    var threshold = 50;
                    wasAtBottom = (this.scrollHeight - this.scrollTop - this.clientHeight) < threshold;
                    lastScrollTop = this.scrollTop;
                    
                    scrollTimeout = setTimeout(function() {
                        isUserScrolling = false;
                    }, 150);
                });
            }
        }

        window.addEventListener('load', function() {
            setTimeout(function() {
                setupScrollMonitoring();
                scrollToBottom(true);
                var txtMessage = document.getElementById('<%= txtMessage.ClientID %>');
                if (txtMessage) {
                    txtMessage.focus();
                }
            }, 300);
        });

        var prm = Sys.WebForms.PageRequestManager.getInstance();
        if (prm) {
            prm.add_initializeRequest(function(sender, args) {
                var container = document.getElementById('chatMessagesContainer');
                if (container) {
                    lastScrollHeight = container.scrollHeight;
                    lastScrollTop = container.scrollTop;
                }
            });

            prm.add_endRequest(function(sender, args) {
                if (args.get_error() == null) {
                    var container = document.getElementById('chatMessagesContainer');
                    if (container) {
                        var heightChanged = container.scrollHeight !== lastScrollHeight;
                        
                        if (heightChanged) {
                            if (wasAtBottom) {
                                setTimeout(function() {
                                    scrollToBottom(true);
                                }, 50);
                            } else {
                                container.scrollTop = lastScrollTop;
                            }
                        }
                        
                        setupScrollMonitoring();
                    }
                }
            });
        }

        var updateInProgress = false;
        if (prm) {
            prm.add_beginRequest(function(sender, args) {
                if (updateInProgress) {
                    args.set_cancel(true);
                }
                updateInProgress = true;
            });

            prm.add_endRequest(function() {
                updateInProgress = false;
            });
        }

        // Call Feature Mock
        function startCall(type) {
            var name = document.getElementById('<%= lblReceiverName.ClientID %>').innerText;
            var callType = type === 'video' ? 'Video' : 'Voice';
            var icon = type === 'video' ? 'fa-video' : 'fa-phone-alt';
            alert('Initiating ' + callType + ' call to ' + name + '...\n\n(Note: Live audio/video calling requires advanced WebRTC and SignalR integration, which is currently a UI placeholder)');
        }
    </script>
</asp:Content>

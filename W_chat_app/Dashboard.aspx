<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="WhatsAppChatApp.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .welcome-container {
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100%;
            background: linear-gradient(135deg, #e5ddd5 0%, #f0ebe5 100%);
        }
        
        .welcome-content {
            text-align: center;
            padding: 40px;
            max-width: 500px;
        }
        
        .welcome-icon {
            font-size: 120px;
            background: linear-gradient(135deg, #800080 0%, #128C7E 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 30px;
            animation: pulse 2s ease-in-out infinite;
        }
        
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        .welcome-content h2 {
            font-size: 32px;
            font-weight: 700;
            color: #128C7E;
            margin-bottom: 15px;
        }
        
        .welcome-content p {
            font-size: 16px;
            color: #667781;
            margin-bottom: 10px;
            line-height: 1.6;
        }
        
        .feature-list {
            margin-top: 30px;
            text-align: left;
        }
        
        .feature-item {
            display: flex;
            align-items: center;
            padding: 12px 20px;
            background: white;
            border-radius: 10px;
            margin-bottom: 10px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }
        
        .feature-item i {
            font-size: 24px;
            color: #800080;
            margin-right: 15px;
            width: 30px;
        }
        
        .feature-item span {
            font-size: 14px;
            color: #333;
        }
        
        @media (max-width: 768px) {
            .welcome-icon {
                font-size: 80px;
            }
            
            .welcome-content h2 {
                font-size: 24px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="welcome-container">
        <div class="welcome-content">
            <div class="welcome-icon">
                <i class="fab fa-whatsapp"></i>
            </div>
            <h2>WhatsApp Web</h2>
            <p>Send and receive messages without keeping your phone online.</p>
            <p class="small text-muted">Select a user from the sidebar to start chatting</p>
            
            <div class="feature-list">
                <div class="feature-item">
                    <i class="fas fa-comments"></i>
                    <span>Real-time messaging with automatic updates</span>
                </div>
                <div class="feature-item">
                    <i class="fas fa-shield-alt"></i>
                    <span>Secure and private conversations</span>
                </div>
                <div class="feature-item">
                    <i class="fas fa-mobile-alt"></i>
                    <span>Responsive design for all devices</span>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WhatsAppChatApp.Register" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Register - ChatApp</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            background: linear-gradient(135deg, #f7f7f7 0%, #f7f7f7 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            padding: 20px;
        }
        
        .register-container {
            max-width: 420px;
            width: 100%;
        }
        
        .card {
            border-radius: 15px;
            border: none;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
            overflow: hidden;
            animation: slideUp 0.5s ease-out;
            background: white;
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .card-header {
            background: linear-gradient(135deg, #c359d4 0%, #764ba2 100%);
            color: white;
            padding: 30px 120px;
            text-align: center;
            border: none;
        }
        
        .chat-logo {
            font-size: 70px;
            margin-bottom: 12px;
            display: inline-block;
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        .card-header h3 {
            font-weight: 600;
            margin-bottom: 5px;
            font-size: 24px;
        }
        
        .card-header p {
            opacity: 0.95;
            font-size: 14px;
            margin: 0;
        }
        
        .card-body {
            padding: 30px 28px;
        }
        
        .step-indicator {
            display: flex;
            justify-content: center;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .step {
            width: 35px;
            height: 35px;
            border-radius: 50%;
            background: #e0e0e0;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 14px;
            color: #999;
        }
        
        .step.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .step-line {
            width: 40px;
            height: 2px;
            background: #e0e0e0;
            margin: 0 8px;
        }
        
        .form-label {
            font-weight: 500;
            color: #333;
            margin-bottom: 6px;
            font-size: 13px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .form-label i {
            color: #667eea;
            font-size: 14px;
        }
        
        .input-group-custom {
            margin-bottom: 18px;
        }
        
        .input-icon {
            position: relative;
        }
        
        .input-icon i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #999;
            font-size: 15px;
        }
        
        .form-control {
            padding: 11px 15px 11px 42px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 14px;
            transition: all 0.3s ease;
            height: 45px;
        }
        
        .form-control:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 0.15rem rgba(102, 126, 234, 0.15);
            outline: none;
        }
        
        .form-control::placeholder {
            color: #aaa;
            font-size: 13px;
        }
        
        .btn-chat {
            background: linear-gradient(135deg, #c359d4 0%, #764ba2 100%);
            color: white;
            border: none;
            padding: 12px 20px;
            border-radius: 8px;
            font-size: 15px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
        }
        
        .btn-chat:hover {
            background: linear-gradient(135deg, #5568d3 0%, #6a3f8f 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(102, 126, 234, 0.4);
            color: white;
        }
        
        .btn-chat:active {
            transform: translateY(0);
        }
        
        .btn-outline-secondary {
            border: 2px solid #ddd;
            color: #666;
            border-radius: 8px;
            padding: 10px 18px;
            font-weight: 500;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        
        .btn-outline-secondary:hover {
            background: #f5f5f5;
            border-color: #ccc;
            color: #333;
        }
        
        .btn-link {
            color: #667eea;
            text-decoration: none;
            font-weight: 500;
            font-size: 14px;
        }
        
        .btn-link:hover {
            color: #764ba2;
            text-decoration: underline;
        }
        
        .alert {
            border-radius: 8px;
            padding: 10px 13px;
            font-size: 13px;
            border: none;
            margin-bottom: 15px;
        }
        
        .alert-success {
            background: #e6f7ed;
            color: #00a651;
        }
        
        .alert-danger {
            background: #ffe6e6;
            color: #d32f2f;
        }
        
        .alert-info {
            background: #e3f2fd;
            color: #1976d2;
        }
        
        .otp-input {
            letter-spacing: 12px;
            font-size: 28px !important;
            font-weight: 700;
            text-align: center;
            padding: 18px !important;
            height: auto !important;
        }
        
        .otp-info {
            background: #f8f9fa;
            border-left: 4px solid #667eea;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 18px;
            font-size: 13px;
        }
        
        .otp-info i {
            color: #667eea;
            margin-right: 6px;
        }
        
        .otp-info .small {
            font-size: 12px;
            margin-top: 4px;
        }
        
        .text-danger {
            font-size: 12px;
            margin-top: 4px;
        }
        
        .login-link {
            text-align: center;
            margin-top: 15px;
        }
        
        .login-link a {
            color: #667eea;
            text-decoration: none;
            font-weight: 500;
            font-size: 14px;
        }
        
        .login-link a:hover {
            color: #764ba2;
            text-decoration: underline;
        }
        
        @media (max-width: 576px) {
            .card-body {
                padding: 25px 20px;
            }
            
            .card-header {
                padding: 25px 18px;
            }
            
            .chat-logo {
                font-size: 55px;
            }
            
            .card-header h3 {
                font-size: 22px;
            }
            
            .otp-input {
                letter-spacing: 8px;
                font-size: 24px !important;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="register-container">
            <div class="card">
                <asp:Panel ID="pnlRegister" runat="server" DefaultButton="btnRegister">
                    <div class="card-header">
                        <div class="step-indicator">
                            <div class="step active">1</div>
                            <div class="step-line"></div>
                            <div class="step">2</div>
                        </div>
                        <div class="chat-logo">
                            <i class="fas fa-comments"></i>
                        </div>
                        <h3>Create Account</h3>
                        <p>Register to start chatting</p>
                    </div>
                    <div class="card-body">
                        <asp:Label ID="lblMessage" CssClass="alert" runat="server" Visible="false" />
                        
                        <div class="input-group-custom">
                            <label class="form-label"><i class="fas fa-user"></i> Your Name</label>
                            <div class="input-icon">
                                <i class="fas fa-user"></i>
                                <asp:TextBox ID="txtUsername" CssClass="form-control" placeholder="Enter your name" 
                                    runat="server" autocomplete="name" />
                            </div>
                            <asp:RequiredFieldValidator ControlToValidate="txtUsername" runat="server" 
                                ErrorMessage="Name is required" CssClass="text-danger" Display="Dynamic" />
                        </div>
                        
                        <div class="input-group-custom">
                            <label class="form-label"><i class="fas fa-phone"></i> Phone Number</label>
                            <div class="input-icon">
                                <i class="fas fa-phone"></i>
                                <asp:TextBox ID="txtPhone" CssClass="form-control" placeholder="Enter mobile number" 
                                    runat="server" MaxLength="15" autocomplete="tel" />
                            </div>
                            <asp:RequiredFieldValidator ControlToValidate="txtPhone" runat="server" 
                                ErrorMessage="Phone number is required" CssClass="text-danger" Display="Dynamic" />
                        </div>
                        
                        <asp:Button ID="btnRegister" CssClass="btn btn-chat w-100" Text="Send OTP" OnClick="btnRegister_Click" runat="server" />
                        
                        <div class="login-link">
                            <a href="Login.aspx">
                                <i class="fas fa-sign-in-alt"></i> Already have an account? Login
                            </a>
                        </div>
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlOTP" runat="server" Visible="false" DefaultButton="btnVerify">
                    <div class="card-header">
                        <div class="step-indicator">
                            <div class="step">
                                <i class="fas fa-check"></i>
                            </div>
                            <div class="step-line"></div>
                            <div class="step active">2</div>
                        </div>
                        <h3><i class="fas fa-shield-alt"></i> Verify OTP</h3>
                        <p>Enter the verification code</p>
                    </div>
                    <div class="card-body">
                        <asp:Label ID="lblMessageOTP" CssClass="alert" runat="server" Visible="false" />
                        
                        <div class="otp-info">
                            <div><i class="fas fa-info-circle"></i><strong>OTP: 1234</strong></div>
                            <p class="mb-0 small text-muted">Sent to: <asp:Label ID="lblPhoneDisplay" runat="server" /></p>
                        </div>
                        
                        <div class="mb-3">
                            <asp:TextBox ID="txtOTP" CssClass="form-control otp-input" 
                                MaxLength="4" placeholder="1234" runat="server" autocomplete="one-time-code" />
                            <asp:RequiredFieldValidator ControlToValidate="txtOTP" runat="server" 
                                ErrorMessage="OTP is required" CssClass="text-danger" Display="Dynamic" />
                        </div>
                        
                        <asp:Button ID="btnVerify" CssClass="btn btn-chat w-100 mb-2" 
                            Text="Verify & Register" OnClick="btnVerify_Click" runat="server" />
                        <asp:Button ID="btnResend" CssClass="btn btn-link w-100 mb-2" 
                            Text="Resend OTP" OnClick="btnResend_Click" CausesValidation="false" runat="server" />
                        <asp:Button ID="btnBack" CssClass="btn btn-outline-secondary w-100" 
                            Text="? Change Details" OnClick="btnBack_Click" CausesValidation="false" runat="server" />
                    </div>
                </asp:Panel>
            </div>
        </div>
    </form>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        window.addEventListener('load', function() {
            var otpInput = document.getElementById('<%= txtOTP.ClientID %>');
            var usernameInput = document.getElementById('<%= txtUsername.ClientID %>');
            
            if (otpInput && <%= pnlOTP.Visible.ToString().ToLower() %>) {
                otpInput.focus();
            } else if (usernameInput) {
                usernameInput.focus();
            }
        });
    </script>
</body>
</html>

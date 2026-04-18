# WhatsApp-Style Chat Application

A real-time chat application built with ASP.NET WebForms (.NET Framework 4.7.2) featuring WhatsApp-like UI, OTP-based registration, and polling-based real-time messaging.

## Features

- **User Registration with OTP Verification**
  - Default OTP: 1234
  - 5-minute OTP expiration
  - Phone number verification

- **Simple Login System**
  - Username/Password authentication
  - Session management
  - Auto-redirect for authenticated users

- **WhatsApp-Style Dashboard**
  - Responsive sidebar with user list
  - Real-time chat interface
  - Message bubbles (sent/received)
  - Timestamps
  - Auto-scroll to latest messages

- **Real-time Chat Polling**
  - Messages refresh every 2 seconds
  - No page reload required
  - UpdatePanel for seamless updates

- **Two-Tier Architecture**
  - Direct ADO.NET connection to SQL Server
  - DBHelper class for all database operations
  - No ORM dependencies

## Technology Stack

- **Frontend:** ASP.NET WebForms, Bootstrap 5, CSS3
- **Backend:** C# (.NET Framework 4.7.2), ADO.NET
- **Database:** SQL Server (LocalDB/SQL Server Express)
- **Real-time:** ASP.NET Timer with UpdatePanel (Polling every 2 seconds)

## Setup Instructions

### 1. Database Setup

1. Open SQL Server Management Studio or Visual Studio's SQL Server Object Explorer
2. Connect to `(localdb)\MSSQLLocalDB` or your SQL Server instance
3. Run the `DatabaseSetup.sql` script to create the ChatDB database and tables
4. Verify tables are created: Users, OTPs, Messages

### 2. Connection String Configuration

The connection string is already configured in `Web.config`:

```xml
<connectionStrings>
  <add name="ChatDB" 
       connectionString="Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=ChatDB;Integrated Security=True" 
       providerName="System.Data.SqlClient"/>
</connectionStrings>
```

If using SQL Server Express, update to:
```xml
connectionString="Data Source=.\SQLEXPRESS;Initial Catalog=ChatDB;Integrated Security=True"
```

### 3. Build and Run

1. Open the solution in Visual Studio 2022
2. Restore NuGet packages (if any)
3. Build the solution (Ctrl+Shift+B)
4. Run the application (F5)

## Usage Guide

### Registration

1. Navigate to `Register.aspx`
2. Enter username, password, phone number, and email (optional)
3. Click "Send OTP"
4. Enter OTP: **1234** (default)
5. Click "Verify & Register"
6. You'll be redirected to Login page

### Login

1. Navigate to `Login.aspx`
2. Enter your username and password
3. Click "Login"
4. You'll be redirected to Dashboard

### Chatting

1. After login, you'll see the Dashboard with a user list on the left
2. Click on any user to open a chat
3. Type your message in the input box
4. Press Enter or click "Send"
5. Messages will appear in real-time (polling every 2 seconds)

## File Structure

```
W_chat_app/
??? DBHelper.cs                  # Database operations helper (Two-tier ADO.NET)
??? Default.aspx(.cs)            # Landing page with redirect logic
??? Login.aspx(.cs)              # Login page (no master page)
??? Register.aspx(.cs)           # Registration page (no master page)
??? Dashboard.aspx(.cs)          # Main dashboard (uses Site.Master)
??? Chat.aspx(.cs)               # Chat interface (uses Site.Master)
??? Site.Master(.cs)             # Master page with sidebar
??? Web.config                   # Configuration file
??? DatabaseSetup.sql            # Database schema script
??? README.md                    # This file
```

## Database Schema

### Users Table
- UserID (PK, Identity)
- Username (Unique)
- Password
- Email
- Phone
- IsActive
- CreatedDate

### OTPs Table
- OTPID (PK, Identity)
- Phone
- OTP (Default: '1234')
- Expires (5 minutes from creation)
- IsUsed

### Messages Table
- MessageID (PK, Identity)
- SenderID (FK to Users)
- ReceiverID (FK to Users)
- MessageText
- Timestamp
- IsRead

## Testing

### Quick Test with Sample Users

The database script creates two test users:
- **Username:** testuser1, **Password:** password123
- **Username:** testuser2, **Password:** password123

You can login with these accounts and start chatting immediately.

### Manual Testing

1. Register two different users
2. Login with first user
3. Open another browser (or incognito window)
4. Login with second user
5. Send messages between them
6. Verify real-time updates (2-second polling)

## Customization

### Change OTP Value
Edit `DBHelper.cs`, `InsertOTP()` method to change default OTP from '1234'.

### Adjust Polling Interval
Edit `Chat.aspx`, change Timer interval:
```xml
<asp:Timer ID="Timer1" runat="server" Interval="2000" OnTick="Timer1_Tick" />
```
(2000 = 2 seconds)

### Styling
- WhatsApp colors defined in CSS variables (--whatsapp-green, --light-green, etc.)
- Bootstrap 5 classes used throughout
- Custom styles in Site.Master and page-specific <style> blocks

## Security Notes

?? **This is a learning/demo project. For production use:**

1. Hash passwords (use BCrypt or ASP.NET Identity)
2. Use real SMS gateway for OTP (Twilio, etc.)
3. Add HTTPS/SSL
4. Implement proper input validation and sanitization
5. Add CSRF protection
6. Use parameterized queries (already implemented)
7. Consider using SignalR for true real-time communication

## Troubleshooting

### Database Connection Issues
- Verify SQL Server/LocalDB is running
- Check connection string in Web.config
- Ensure ChatDB database exists

### OTP Not Working
- Default OTP is always '1234'
- Check OTPs table for recent entries
- Verify expiration time (5 minutes)

### Messages Not Appearing
- Check browser console for JavaScript errors
- Verify both users exist in Users table
- Check Messages table for data
- Ensure Timer is enabled in Chat.aspx

## Future Enhancements

- Image/file sharing
- Group chat support
- Message status (delivered, read)
- Typing indicators
- User profile pictures
- Search functionality
- Message notifications
- SignalR integration for true real-time

## License

This is a demo/learning project. Feel free to use and modify as needed.

## Support

For issues or questions, please check:
1. Database is properly set up
2. Connection string is correct
3. All files are present
4. Build is successful with no errors

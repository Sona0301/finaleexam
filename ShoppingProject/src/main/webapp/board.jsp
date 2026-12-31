<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
    String loginUsername = (String) session.getAttribute("username");

    if (loginUsername == null || loginUsername.trim().isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%!
    public String escapeHTML(String str) {
        if (str == null) return "";
        return str.replace("&", "&amp;")
                  .replace("<", "&lt;")
                  .replace(">", "&gt;")
                  .replace("\"", "&quot;")
                  .replace("'", "&#39;");
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPassword = "db_password";

    String error = "";
    String username = (String) session.getAttribute("username");

    // 投稿処理
    if ("POST".equals(request.getMethod())) {

        String content = request.getParameter("content");

        if (content == null || content.trim().isEmpty()) {
            error = "請輸入留言內容！";
        } else {

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");

                try (Connection conn = DriverManager.getConnection(
                        url, dbUser, dbPassword)) {

                    String sql = "INSERT INTO messages (username, content) VALUES (?, ?)";

                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        pstmt.setString(1, username);
                        pstmt.setString(2, content.trim());
                        pstmt.executeUpdate();
                    }
                }

                response.sendRedirect("board.jsp");
                return;

            } catch (Exception e) {
                error = "留言發送失敗：" + e.getMessage();
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>留言板</title>
</head>
<body>

<h2>留言板</h2>

<p>登入帳號：Guest（測試用）</p>

<form action="board.jsp" method="post">

    <p>留言內容：</p>

    <textarea name="content" rows="5" cols="40"></textarea>

    <br><br>

    <button type="submit">送出留言</button>

</form>

<% if (!error.isEmpty()) { %>
    <p style="color:red;">
        <%= escapeHTML(error) %>
    </p>
<% } %>

<hr>

<h3>留言紀錄</h3>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        try (Connection conn = DriverManager.getConnection(
                url, dbUser, dbPassword)) {

            String sql = "SELECT username, content, created_at FROM messages ORDER BY created_at DESC";

            try (PreparedStatement pstmt = conn.prepareStatement(sql);
                 ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {
%>

    <div style="border-bottom:1px solid #ccc; padding:10px;">

        <strong><%= escapeHTML(rs.getString("username")) %></strong>

        <p><%= escapeHTML(rs.getString("content")) %></p>

        <small><%= rs.getTimestamp("created_at") %></small>

    </div>

<%
                }
            }
        }

    } catch (Exception e) {
        out.println("<p style='color:red;'>資料讀取失敗：" 
                    + escapeHTML(e.getMessage()) + "</p>");
    }
%>

</body>
</html>
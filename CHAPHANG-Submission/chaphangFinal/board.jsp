<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
    String loginUsername = (String) session.getAttribute("username");

    if (session.getAttribute("member_id")==null || loginUsername == null || loginUsername.trim().isEmpty()) {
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


    String error = "";
    String username = (String) session.getAttribute("username");

    // 新增留言
    if ("POST".equals(request.getMethod())) {

        String content = request.getParameter("content");

        if (content == null || content.length()>2000 || content.trim().isEmpty()) {
            error = "請輸入 1 至 2,000 字的留言。";
        } else {

            try {

                try (Connection conn = openDB()) {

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
                error="留言發送失敗。";application.log("board",e);
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
<meta charset="UTF-8">
<title>留言板</title>
</head>
<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h2>留言板</h2>

<p>登入帳號：<%= hx(loginUsername) %></p>

<form action="board.jsp" method="post">
<input type="hidden" name="csrf" value="<%=shopToken%>">

    <p>留言內容</p>

    <textarea name="content" required maxlength="2000" rows="5" cols="40"></textarea>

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

        try (Connection conn = openDB()) {

            String sql = "SELECT username, content, created_at FROM messages ORDER BY created_at DESC, message_id DESC";

            try (PreparedStatement pstmt = conn.prepareStatement(sql);
                 ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {
%>

    <article class="panel">

        <strong><%= escapeHTML(rs.getString("username")) %></strong>

        <p><%= escapeHTML(rs.getString("content")) %></p>

        <small><%= rs.getTimestamp("created_at") %></small>

    </article>

<%
                }
            }
        }

    } catch (Exception e) {
        application.log("board",e);out.println("留言讀取失敗");
    }
%>

</body>
</html>
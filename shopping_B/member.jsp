
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%
    Integer memberId =
        (Integer) session.getAttribute("member_id");

    String username =
        (String) session.getAttribute("username");

    if (memberId == null || username == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    String safeUsername = username
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\"", "&quot;")
        .replace("'", "&#39;");
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8">
    <title>會員中心</title>
</head>
<body>

    <h1>會員中心</h1>

    <h2>歡迎，<%= safeUsername %>！</h2>

    <p>會員編號：<%= memberId %></p>
    <p>登入狀態：已登入</p>

    <form method="post" action="logout.jsp">
        <button type="submit">登出</button>
    </form>

</body>
</html>

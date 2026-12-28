
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ include file="/WEB-INF/jspf/password.jspf" %>

<%
    request.setCharacterEncoding("UTF-8");

    String msg = "";

    if (session.getAttribute("member_id") != null) {
        response.sendRedirect("member.jsp");
        return;
    }

    if ("1".equals(request.getParameter("registered"))) {
        msg = "註冊成功，請登入！";
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        username = username == null ? "" : username.trim();

        if (username.isEmpty() ||
            username.length() > 50 ||
            password == null ||
            password.isEmpty() ||
            password.length() > 128) {

            msg = "請輸入有效的帳號與密碼";

        } else {

            String sql = "SELECT member_id, username, "
           + "password_hash, role FROM members "
           + "WHERE username = ?";

            try (Connection conn = openDB();
                 PreparedStatement ps =
                     conn.prepareStatement(sql)) {

                ps.setString(1, username);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next() &&
                        verifyPassword(
                            password,
                            rs.getString("password_hash")
                        )) {

                        request.changeSessionId();

                        session.setAttribute(
                            "member_id",
                            rs.getInt("member_id")
                        );

                        session.setAttribute(
                            "username",
                            rs.getString("username")
                        );
						
						session.setAttribute(
							"role",
							rs.getString("role")
						);

                        response.sendRedirect("member.jsp");
                        return;

                    } else {
                        msg = "帳號或密碼錯誤";
                    }
                }

            } catch (Exception e) {

                application.log("登入失敗", e);
                msg = "登入失敗，請稍後再試";
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8">
    <title>會員登入</title>
</head>
<body>

    <h1>會員登入</h1>

    <p><%= msg %></p>

    <form method="post" action="login.jsp">

        會員帳號：
        <input type="text" name="username"
               maxlength="50" required>
        <br><br>

        會員密碼：
        <input type="password" name="password"
               maxlength="128" required>
        <br><br>

        <button type="submit">登入</button>

    </form>

    <br>

    <a href="register.jsp">還沒有帳號？立即註冊</a>

</body>
</html>

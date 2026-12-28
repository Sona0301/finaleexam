
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>
<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ include file="/WEB-INF/jspf/password.jspf" %>

<%
    request.setCharacterEncoding("UTF-8");

    String msg = "";

    if ("1".equals(request.getParameter("success"))) {
        msg = "註冊成功！";
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirm");
        String email = request.getParameter("email");

        username = username == null ? "" : username.trim();
        email = email == null ? "" : email.trim();

        if (username.isEmpty() || username.length() > 50) {

            msg = "請輸入有效的帳號";

        } else if (password == null ||
                   password.length() < 8 ||
                   password.length() > 128) {

            msg = "密碼長度須為8至128個字元";

        } else if (!password.equals(confirm)) {

            msg = "兩次輸入的密碼不一致";

        } else if (email.length() > 100) {

            msg = "電子郵件長度超過限制";

        } else {

            String sql = "INSERT INTO members "
                       + "(username, password_hash, email) "
                       + "VALUES (?, ?, ?)";

            try (Connection conn = openDB();
                 PreparedStatement ps =
                     conn.prepareStatement(sql)) {

                ps.setString(1, username);
                ps.setString(2, hashPassword(password));
                ps.setString(3, email);

                ps.executeUpdate();

                response.sendRedirect("login.jsp?registered=1");
                return;

            } catch (SQLException e) {

                if (e.getErrorCode() == 1062) {
                    msg = "此帳號已被註冊";
                } else {
                    application.log("註冊失敗", e);
                    msg = "註冊失敗，請稍後再試";
                }

            } catch (Exception e) {

                application.log("註冊失敗", e);
                msg = "註冊失敗，請稍後再試";
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8">
    <title>會員註冊</title>
</head>
<body>

    <h1>會員註冊</h1>

    <p><%= msg %></p>

    <form method="post" action="register.jsp">

        會員帳號：
        <input type="text" name="username"
               maxlength="50" required>
        <br><br>

        會員密碼：
        <input type="password" name="password"
               minlength="8" maxlength="128" required>
        <br><br>

        確認密碼：
        <input type="password" name="confirm" required>
        <br><br>

        電子郵件：
        <input type="email" name="email" maxlength="100">
        <br><br>

        <button type="submit">註冊會員</button>

    </form>

</body>
</html>

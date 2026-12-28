
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ page import="java.util.Locale" %>

<%
    request.setCharacterEncoding("UTF-8");

    String msg = "";

    String status = request.getParameter("status");

    if ("success".equals(status)) {

        msg = "訂閱成功！";

    } else if ("duplicate".equals(status)) {

        msg = "此電子郵件已經訂閱過了！";

    } else if ("invalid".equals(status)) {

        msg = "請輸入有效的電子郵件！";

    } else if ("error".equals(status)) {

        msg = "訂閱失敗，請稍後再試。";
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String email = request.getParameter("email");

        email = email == null
            ? ""
            : email.trim().toLowerCase(Locale.ROOT);

        if (email.isEmpty() ||
            email.length() > 100 ||
            !email.matches(
                "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"
            )) {

            response.sendRedirect(
                "subscribe.jsp?status=invalid"
            );

            return;
        }

        String sql =
            "INSERT INTO subscriptions (email) VALUES (?)";

        try (Connection conn = openDB();
             PreparedStatement ps =
                 conn.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.executeUpdate();

            response.sendRedirect(
                "subscribe.jsp?status=success"
            );

            return;

        } catch (SQLException e) {

            if (e.getErrorCode() == 1062) {

                response.sendRedirect(
                    "subscribe.jsp?status=duplicate"
                );

            } else {

                application.log("電子報訂閱失敗", e);

                response.sendRedirect(
                    "subscribe.jsp?status=error"
                );
            }

            return;

        } catch (Exception e) {

            application.log("電子報訂閱失敗", e);

            response.sendRedirect(
                "subscribe.jsp?status=error"
            );

            return;
        }
    }
%>

<!DOCTYPE html>
<html lang="zh-Hant">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>電子報訂閱</title>

    <link rel="stylesheet" href="member.css">

</head>

<body>

<main class="card">

    <h1>NEWSLETTER</h1>

    <p>訂閱電子報，接收品牌最新消息。</p>

    <form method="post" action="subscribe.jsp">

        <label>

            電子郵件

            <input type="email"
                   name="email"
                   maxlength="100"
                   placeholder="example@example.com"
                   required>

        </label>

        <button type="submit">Subscribe</button>

        </form>

    <p role="status"><%= msg %></p>

    <p>
        <a href="index.jsp">Back to Home</a>
    </p>

</main>

</body>
</html>

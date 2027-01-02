
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%@ page import="java.util.UUID" %>

<%!
    private String escapeHtml(String value) {

        if (value == null) return "";

        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>

<%
    request.setCharacterEncoding("UTF-8");
    response.setHeader("Cache-Control", "no-store");

    Integer memberId =
        (Integer) session.getAttribute("member_id");

    if (memberId == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    String username = "";
    String fullName = "";
    String phone = "";
    String address = "";
    String email = "";
    String msg = "";

    boolean loaded = false;

    String sql =
        "SELECT username, full_name, phone, address, email "
        + "FROM members WHERE member_id = ?";

    try (Connection conn = openDB();
         PreparedStatement ps =
             conn.prepareStatement(sql)) {

        ps.setInt(1, memberId);

        try (ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {

                username = rs.getString("username");
                fullName = rs.getString("full_name");
                phone = rs.getString("phone");
                address = rs.getString("address");
                email = rs.getString("email");

                loaded = true;

            } else {

                session.invalidate();
                response.sendRedirect("login.jsp");
                return;
            }
        }

    } catch (Exception e) {

        application.log("會員資料讀取失敗", e);
        msg = "Unable to load profile.";
    }

    String status = request.getParameter("status");

    if (loaded) {
        if ("success".equals(status)) {
            msg = "Changes saved.";
        } else if ("invalid".equals(status)) {
            msg = "Please check your input.";
        } else if ("error".equals(status)) {
            msg = "Unable to save changes.";
        }
    }

    String csrfToken =
        (String) session.getAttribute("profile_csrf");

    if (csrfToken == null) {

        csrfToken = UUID.randomUUID().toString();

        session.setAttribute(
            "profile_csrf", csrfToken
        );
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>My Account</title>

    <link rel="stylesheet" href="member.css">
</head>

<body>

<nav style="flex-wrap:wrap;gap:10px 14px">
    <a href="index.jsp">Home</a>
    <a href="products.jsp">全部商品</a>
    <a href="board.jsp">留言板</a><a href="cart.jsp">Cart</a>
    <a href="member.jsp">My Account</a>
    <a href="orderHistory.jsp">My Orders</a>
    <% if(session.getAttribute("member_id")!=null && "admin".equals(session.getAttribute("role"))){ %>
    <a href="adminProducts.jsp">商品管理</a><a href="adminOrders.jsp">訂單管理</a>
    <% } %>
</nav>

<main class="card">

    
	<h1>My Account</h1>

	<% if (loaded) { %>
		<p style="margin-bottom: 18px;">
			Welcome, <%= escapeHtml(username) %>!
		</p>
	<% } %>


    <% if (loaded) { %>

    <form method="post" action="update_member.jsp">

        <input type="hidden" name="csrf_token"
               value="<%= escapeHtml(csrfToken) %>">

        <label>
            Username

            <input type="text"
                   value="<%= escapeHtml(username) %>"
                   readonly>
        </label>

        <label>
            Email

            <input type="email"
                   value="<%= escapeHtml(email) %>"
                   readonly>
        </label>

        <label>
            Name

            <input type="text"
                   name="full_name"
                   value="<%= escapeHtml(fullName) %>"
                   maxlength="100"
                   required>
        </label>

        <label>
            Phone

            <input type="tel"
                   name="phone"
                   value="<%= escapeHtml(phone) %>"
                   maxlength="30">
        </label>

        <label>
            Address

            <input type="text"
                   name="address"
                   value="<%= escapeHtml(address) %>"
                   maxlength="255">
        </label>

        <button type="submit">Save changes</button>

    </form>

    <% } %>

    <p>
        <form method="post" action="logout.jsp">
            <button type="submit">Log out</button>
        </form>
    </p>

    <p role="status"><%= escapeHtml(msg) %></p>

</main>

</body>
</html>

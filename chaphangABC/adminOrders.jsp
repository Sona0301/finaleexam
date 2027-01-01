<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
request.setCharacterEncoding("UTF-8");

// 確認管理者是否已登入
Integer memberId = (Integer) session.getAttribute("member_id");
String role = (String) session.getAttribute("role");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

if (!"admin".equals(role)) {
    response.sendError(403);
    return;
}

// 資料庫連線設定

String[] statuses = {
    "未處理",
    "處理中",
    "已出貨",
    "配送中",
    "已完成"
};
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
    <meta charset="UTF-8">
    <title>Admin Orders</title>
</head>
<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h2>訂單管理</h2>

<table border="1" cellpadding="10">
    <tr>
        <th>訂單編號</th>
        <th>會員編號</th>
        <th>會員帳號</th>
        <th>訂購時間</th>
        <th>總金額</th>
        <th>狀態</th>
        <th>更新狀態</th>
    </tr>

<%
try {

    try (Connection conn = openDB()) {

        String sql =
            "SELECT o.order_id, o.member_id, m.username, " +
            "o.created_at, o.total_amount, o.status " +
            "FROM orders o " +
            "JOIN members m ON o.member_id = m.member_id " +
            "ORDER BY o.created_at DESC, o.order_id DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            boolean hasOrders = false;

            while (rs.next()) {
                hasOrders = true;

                int orderId = rs.getInt("order_id");
                int orderMemberId = rs.getInt("member_id");
                String username = rs.getString("username");
                Timestamp createdAt = rs.getTimestamp("created_at");
                double totalAmount = rs.getDouble("total_amount");
                String status = rs.getString("status");
%>

    <tr>
        <td><a href="orderDetail.jsp?order_id=<%=orderId%>"><%=orderId%></a></td>
        <td><%= orderMemberId %></td>
        <td><%= hx(username) %></td>
        <td><%= createdAt %></td>
        <td>NT$ <%= String.format("%.2f", totalAmount) %></td>
        <td><%= hx(status) %></td>

        <td>
            <form action="updateOrderStatus.jsp" method="post">
<input type="hidden" name="csrf" value="<%=shopToken%>">
                <input type="hidden" name="order_id"
                       value="<%= orderId %>">

                <select name="status">
                    <% for (String s : statuses) { %>
                        <option value="<%= s %>"
                            <%= s.equals(status) ? "selected" : "" %>>
                            <%= s %>
                        </option>
                    <% } %>
                </select>

                <button type="submit">更新</button>
            </form>
        </td>
    </tr>

<%
            }

            if (!hasOrders) {
%>
    <tr>
        <td colspan="7">目前沒有訂單。</td>
    </tr>
<%
            }
        }
    }

} catch (Exception e) {
    application.log("shop request",e);out.println("<p>暫時無法完成操作，請稍後再試。</p>");
}
%>

</table>

</body>
</html>
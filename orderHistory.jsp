<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
request.setCharacterEncoding("UTF-8");

// 確認使用者是否已登入
Integer memberId = (Integer) session.getAttribute("member_id");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// 資料庫連線設定
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
<meta charset="UTF-8">
<title>Order History</title>
</head>

<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h2>我的訂單</h2>

<table border="1" cellpadding="10">
    <tr>
        <th>訂單編號</th>
        <th>訂購時間</th>
        <th>總金額</th>
        <th>狀態</th>
    </tr>

<%
try {
    


    try (Connection conn = openDB()) {

        // 取得目前會員的訂單紀錄
        String sql =
            "SELECT order_id, created_at, total_amount, status " +
            "FROM orders " +
            "WHERE member_id = ? " +
            "ORDER BY created_at DESC, order_id DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, memberId);

            try (ResultSet rs = pstmt.executeQuery()) {

                boolean hasOrders = false;

                while (rs.next()) {
                    hasOrders = true;

                    int orderId = rs.getInt("order_id");
                    Timestamp createdAt = rs.getTimestamp("created_at");
                    double totalAmount = rs.getDouble("total_amount");
                    String status = rs.getString("status");
%>

<tr>
    <td>
        <a href="orderDetail.jsp?order_id=<%= orderId %>">
            <%= orderId %>
        </a>
    </td>
    <td><%= createdAt %></td>
    <td><%= String.format("%.2f", totalAmount) %></td>
    <td><%= hx(status) %></td>
</tr>

<%
                }

                if (!hasOrders) {
%>
    <tr>
        <td colspan="4">目前沒有訂單。</td>
    </tr>
<%
                }
            }
        }
    }

} catch (Exception e) {
    application.log("shop request",e);out.println("<p>暫時無法完成操作，請稍後再試。</p>");
}
%>

</table>

<br>

<a href="cart.jsp">返回購物車</a>

</body>
</html>
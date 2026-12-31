<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
request.setCharacterEncoding("UTF-8");

// 登入確認
Integer memberId = (Integer) session.getAttribute("member_id");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// 訂單編號
String orderIdParam = request.getParameter("order_id");

if (orderIdParam == null || orderIdParam.trim().isEmpty()) {
    response.sendRedirect("orderHistory.jsp");
    return;
}

int orderId = 0;

try {
    orderId = Integer.parseInt(orderIdParam);

    if (orderId <= 0) {
        response.sendRedirect("orderHistory.jsp");
        return;
    }

} catch (NumberFormatException e) {
    response.sendRedirect("orderHistory.jsp");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Order Details</title>
</head>

<body>

<h1>Order Details</h1>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 訂單基本資料，只允許會員查看自己的訂單
        String orderSql =
            "SELECT order_id, total_amount, status, created_at, " +
            "recipient_name, phone_number, address, payment_method, delivery_method, " +
            "shipping_fee, service_fee " +
            "FROM orders WHERE order_id = ? AND member_id = ?";

        try (PreparedStatement orderPs = conn.prepareStatement(orderSql)) {

            orderPs.setInt(1, orderId);
            orderPs.setInt(2, memberId);

            try (ResultSet orderRs = orderPs.executeQuery()) {

                if (orderRs.next()) {

                    java.math.BigDecimal totalAmount =
                        orderRs.getBigDecimal("total_amount");

                    java.math.BigDecimal shippingFee =
                        orderRs.getBigDecimal("shipping_fee");

                    java.math.BigDecimal serviceFee =
                        orderRs.getBigDecimal("service_fee");
%>

<h2>Order Information</h2>

<p>Order ID: <%= orderRs.getInt("order_id") %></p>
<p>Order Date: <%= orderRs.getTimestamp("created_at") %></p>
<p>Status: <%= orderRs.getString("status") %></p>

<hr>

<h2>Delivery Information</h2>

<p>Recipient Name: <%= orderRs.getString("recipient_name") %></p>
<p>Phone Number: <%= orderRs.getString("phone_number") %></p>
<p>Address: <%= orderRs.getString("address") %></p>
<p>Payment Method: <%= orderRs.getString("payment_method") %></p>
<p>Delivery Method: <%= orderRs.getString("delivery_method") %></p>

<hr>

<h2>Products</h2>

<table border="1" cellpadding="8">
    <tr>
        <th>Product Name</th>
        <th>Unit Price</th>
        <th>Quantity</th>
        <th>Subtotal</th>
    </tr>

<%
                    java.math.BigDecimal productSubtotal =
                        java.math.BigDecimal.ZERO;

                    String detailSql =
                        "SELECT product_name, unit_price, quantity " +
                        "FROM order_details WHERE order_id = ?";

                    try (PreparedStatement detailPs = conn.prepareStatement(detailSql)) {

                        detailPs.setInt(1, orderId);

                        try (ResultSet detailRs = detailPs.executeQuery()) {

                            while (detailRs.next()) {

                                String productName =
                                    detailRs.getString("product_name");

                                java.math.BigDecimal price =
                                    detailRs.getBigDecimal("unit_price");

                                int quantity =
                                    detailRs.getInt("quantity");

                                java.math.BigDecimal subtotal =
                                    price.multiply(
                                        java.math.BigDecimal.valueOf(quantity)
                                    );

                                productSubtotal =
                                    productSubtotal.add(subtotal);
%>

    <tr>
        <td><%= productName %></td>
        <td>NT$ <%= price %></td>
        <td><%= quantity %></td>
        <td>NT$ <%= subtotal %></td>
    </tr>

<%
                            }
                        }
                    }
%>

</table>

<h2>Payment Summary</h2>

<p>Product Subtotal: NT$ <%= productSubtotal %></p>
<p>Shipping Fee: NT$ <%= shippingFee %></p>
<p>Service Fee: NT$ <%= serviceFee %></p>

<hr>

<h2>Total Amount: NT$ <%= totalAmount %></h2>

<%
                } else {
%>

<p>Order not found.</p>

<%
                }
            }
        }
    }

} catch (Exception e) {
    out.println("<p>Error: " + e.getMessage() + "</p>");
    e.printStackTrace();
}
%>

<br>

<a href="orderHistory.jsp">Back to Order History</a>

</body>
</html>
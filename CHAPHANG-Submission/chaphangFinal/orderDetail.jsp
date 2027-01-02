<%@ include file="/WEB-INF/jspf/shop.jspf" %>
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
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
    <meta charset="UTF-8">
    <title>訂單明細</title>
</head>

<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h1>訂單明細</h1>

<%
try {

    try (Connection conn = openDB()) {

        // 會員僅能查看本人訂單，管理員可查看全部訂單。
        String orderSql =
            "SELECT order_id, total_amount, status, created_at, " +
            "recipient_name, phone_number, address, payment_method, delivery_method, " +
            "shipping_fee, service_fee " +
            "FROM orders WHERE order_id = ? AND (member_id = ? OR ? = 1)";

        try (PreparedStatement orderPs = conn.prepareStatement(orderSql)) {

            orderPs.setInt(1, orderId);
            orderPs.setInt(2, memberId);orderPs.setInt(3,"admin".equals(session.getAttribute("role"))?1:0);

            try (ResultSet orderRs = orderPs.executeQuery()) {

                if (orderRs.next()) {

                    java.math.BigDecimal totalAmount =
                        orderRs.getBigDecimal("total_amount");

                    java.math.BigDecimal shippingFee =
                        orderRs.getBigDecimal("shipping_fee");

                    java.math.BigDecimal serviceFee =
                        orderRs.getBigDecimal("service_fee");
%>

<h2>訂單資訊</h2>

<% if(Integer.valueOf(orderId).equals(session.getAttribute("last_order_id"))){session.removeAttribute("last_order_id"); %>
<p class="notice">訂單已成立，感謝您的選購。</p><% } %>
<p>訂單編號　<%= orderRs.getInt("order_id") %></p>
<p>訂購時間　<%= orderRs.getTimestamp("created_at") %></p>
<p>狀態　<%= hx(orderRs.getString("status")) %></p>

<hr>

<h2>配送資訊</h2>

<p>收件人　<%= hx(orderRs.getString("recipient_name")) %></p>
<p>聯絡電話　<%= hx(orderRs.getString("phone_number")) %></p>
<p>收件地址　<%= hx(orderRs.getString("address")) %></p>
<p>付款方式　<%= hx(orderRs.getString("payment_method")) %></p>
<p>配送方式　<%= hx(orderRs.getString("delivery_method")) %></p>

<hr>

<h2>訂購商品</h2>

<table border="1" cellpadding="8">
    <tr>
        <th>商品</th>
        <th>單價</th>
        <th>數量</th>
        <th>小計</th>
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
        <td><%= hx(productName) %></td>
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

<p>商品小計　NT$ <%= productSubtotal %></p>
<p>運費　NT$ <%= shippingFee %></p>
<p>手續費　NT$ <%= serviceFee %></p>

<hr>

<h2>總金額　NT$ <%= totalAmount %></h2>

<%
                } else {
%>

<p>找不到這筆訂單。</p>

<%
                }
            }
        }
    }

} catch (Exception e) {
    application.log("shop request",e);out.println("<p>暫時無法完成操作，請稍後再試。</p>");
}
%>

<br>

<a href="orderHistory.jsp">返回我的訂單</a>

</body>
</html>
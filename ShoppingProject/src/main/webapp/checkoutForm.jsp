<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
Integer memberId = (Integer) session.getAttribute("member_id");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// 取得選擇的商品 ID
String[] selectedProducts = request.getParameterValues("selectedProducts");

if (selectedProducts == null || selectedProducts.length == 0) {
    response.sendRedirect("cart.jsp");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Checkout Information</title>
</head>
<body>

<h2>Checkout Information</h2>

<form action="checkout.jsp" method="post">

    <% for (String productId : selectedProducts) { %>
        <input type="hidden" name="selectedProducts"
               value="<%= productId %>">
    <% } %>

    <label>Recipient Name:</label><br>
    <input type="text" name="recipientName" required><br><br>

    <label>Phone Number:</label><br>
    <input type="tel" name="phoneNumber" required><br><br>

    <label>Address:</label><br>
    <textarea name="address" required></textarea><br><br>

    <label>Payment Method:</label><br>
    <select name="paymentMethod" required>
        <option value="">Select Payment Method</option>
        <option value="Credit Card">Credit Card</option>
        <option value="Cash on Delivery">Cash on Delivery</option>
    </select><br><br>

    <label>Delivery Method:</label><br>
    <select name="deliveryMethod" required>
        <option value="">Select Delivery Method</option>
        <option value="Home Delivery">Home Delivery</option>
        <option value="Convenience Store">Convenience Store</option>
    </select><br><br>

    <button type="submit">Confirm Order</button>

</form>

<br>
<a href="cart.jsp">Back to Cart</a>

</body>
</html>
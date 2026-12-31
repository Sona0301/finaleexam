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
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

double total = 0;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Shopping Cart</title>
</head>
<body>

<h2>Shopping Cart</h2>

<!-- 選擇商品後前往結帳資料頁面 -->
<form id="checkoutForm" action="checkoutForm.jsp" method="post"
      onsubmit="return checkSelection();"></form>

<table border="1" cellpadding="10">
    <tr>
        <th>Select</th>
        <th>Product</th>
        <th>Price</th>
        <th>Quantity</th>
        <th>Subtotal</th>
        <th>Action</th>
    </tr>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 取得目前會員的購物車商品
        String sql =
            "SELECT p.product_id, p.product_name, p.price, c.quantity " +
            "FROM cart c " +
            "JOIN products p ON c.product_id = p.product_id " +
            "WHERE c.member_id = ?";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, memberId);

            try (ResultSet rs = pstmt.executeQuery()) {

                while (rs.next()) {

                    String productName = rs.getString("product_name");
                    double price = rs.getDouble("price");
                    int quantity = rs.getInt("quantity");
                    int productId = rs.getInt("product_id");

                    double subtotal = price * quantity;
                    total += subtotal;
%>

    <tr>
        <td>
            <input type="checkbox"
                   name="selectedProducts"
                   value="<%= productId %>"
                   form="checkoutForm">
        </td>

        <td><%= productName %></td>

        <td><%= String.format("%.2f", price) %></td>

        <td><%= quantity %></td>

        <td><%= String.format("%.2f", subtotal) %></td>

        <td>
            <form action="removeFromCart.jsp" method="post">
                <input type="hidden" name="product_id"
                       value="<%= productId %>">
                <button type="submit">Remove</button>
            </form>
        </td>
    </tr>

<%
                }
            }
        }
    }

} catch (Exception e) {
    out.println("<p>Failed to load cart: " + e.getMessage() + "</p>");
}
%>

</table>

<br>

<button type="submit" form="checkoutForm">
    Checkout Selected Items
</button>

<h3>Total: <%= String.format("%.2f", total) %></h3>

<form action="clearCart.jsp" method="post"
      onsubmit="return confirm('Are you sure you want to clear your cart?');">
    <button type="submit">Clear Cart</button>
</form>

<script>
function checkSelection() {
    const selected = document.querySelectorAll(
        'input[name="selectedProducts"]:checked'
    );

    if (selected.length === 0) {
        alert("Please select at least one product.");
        return false;
    }

    return true;
}
</script>

</body>
</html>
<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
request.setCharacterEncoding("UTF-8");

// 取得商品編號
String productIdParam = request.getParameter("product_id");

if (productIdParam == null || productIdParam.trim().isEmpty()) {
    out.println("<p>Product ID is missing.</p>");
    return;
}

int productId;

try {
    productId = Integer.parseInt(productIdParam);

    if (productId <= 0) {
        out.println("<p>Invalid Product ID.</p>");
        return;
    }

} catch (NumberFormatException e) {
    out.println("<p>Invalid Product ID.</p>");
    return;
}

// 資料庫連線設定
%>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
    <meta charset="UTF-8">
    <title>商品評論</title>
</head>
<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h2>商品評論</h2>

<%
try {

    try (Connection conn = openDB()) {

        String sql =
            "SELECT r.rating, r.comment, r.created_at, m.username " +
            "FROM reviews r " +
            "JOIN members m ON r.member_id = m.member_id " +
            "WHERE r.product_id = ? " +
            "ORDER BY r.created_at DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, productId);

            try (ResultSet rs = pstmt.executeQuery()) {

                boolean hasReviews = false;

                while (rs.next()) {
                    hasReviews = true;

                    int rating = rs.getInt("rating");
                    String comment = rs.getString("comment");
                    Timestamp createdAt = rs.getTimestamp("created_at");
                    String username = rs.getString("username");
%>

<hr>

<p>會員帳號　<%= hx(username) %></p>
<p>評分　<%= rating %> / 5</p>
<p>評論　<%= hx(comment) %></p>
<p>日期　<%= createdAt %></p>

<%
                }

                if (!hasReviews) {
%>

<p>目前沒有這個規格的評論。</p>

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

<a href="products.jsp?id=<%=productId%>">返回商品</a>

</body>
</html>
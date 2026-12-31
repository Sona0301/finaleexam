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

// 取得選擇的商品
String[] selectedProducts = request.getParameterValues("selectedProducts");

//取得收件及付款資料
String recipientName = request.getParameter("recipientName");
String phoneNumber = request.getParameter("phoneNumber");
String address = request.getParameter("address");
String paymentMethod = request.getParameter("paymentMethod");
String deliveryMethod = request.getParameter("deliveryMethod");

//確認資料是否完整
if (recipientName == null || recipientName.trim().isEmpty() ||
 phoneNumber == null || phoneNumber.trim().isEmpty() ||
 address == null || address.trim().isEmpty() ||
 paymentMethod == null || paymentMethod.trim().isEmpty() ||
 deliveryMethod == null || deliveryMethod.trim().isEmpty()) {

 response.sendRedirect("cart.jsp");
 return;
}

if (selectedProducts == null || selectedProducts.length == 0) {
    response.sendRedirect("cart.jsp");
    return;
}

// 驗證商品 ID
int[] productIds = new int[selectedProducts.length];

try {
    for (int i = 0; i < selectedProducts.length; i++) {
        productIds[i] = Integer.parseInt(selectedProducts[i]);

        if (productIds[i] <= 0) {
            throw new NumberFormatException();
        }
    }
} catch (NumberFormatException e) {
    response.sendRedirect("cart.jsp");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 開始交易
        conn.setAutoCommit(false);

        try {
            // 建立商品 ID 的 SQL 參數
            StringBuilder placeholders = new StringBuilder();

            for (int i = 0; i < productIds.length; i++) {
                if (i > 0) {
                    placeholders.append(",");
                }
                placeholders.append("?");
            }

            // 取得選擇的購物車商品
            String cartSql =
                "SELECT p.product_id, p.product_name, p.price, c.quantity " +
                "FROM cart c " +
                "JOIN products p ON c.product_id = p.product_id " +
                "WHERE c.member_id = ? AND c.product_id IN (" + placeholders + ")";

            double subtotal = 0;
            double shippingFee = 60;
            double serviceFee = 10;
            double total = 0;

            int foundProducts = 0;

            try (PreparedStatement pstmt = conn.prepareStatement(cartSql)) {

                pstmt.setInt(1, memberId);

                for (int i = 0; i < productIds.length; i++) {
                    pstmt.setInt(i + 2, productIds[i]);
                }

                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        double price = rs.getDouble("price");
                        int quantity = rs.getInt("quantity");

                        subtotal += price * quantity;
                        foundProducts++;
                    }
                }
            }

            // 確認選擇的商品有效
            if (foundProducts == 0 || total <= 0) {
                throw new Exception("沒有可結帳的商品");
            }
            
         // 計算訂單總金額
            total = subtotal + shippingFee + serviceFee;

         // 新增訂單
            String orderSql =
            	    "INSERT INTO orders " +
            	    "(member_id, total_amount, shipping_fee, service_fee, status, recipient_name, phone_number, address, payment_method, delivery_method) " +
            	    "VALUES (?, ?, ?, ?, '未處理', ?, ?, ?, ?, ?)";

            int orderId;

            try (PreparedStatement pstmt = conn.prepareStatement(
                    orderSql, Statement.RETURN_GENERATED_KEYS)) {

            	pstmt.setInt(1, memberId);
            	pstmt.setDouble(2, total);
            	pstmt.setDouble(3, shippingFee);
            	pstmt.setDouble(4, serviceFee);
            	pstmt.setString(5, recipientName);
            	pstmt.setString(6, phoneNumber);
            	pstmt.setString(7, address);
            	pstmt.setString(8, paymentMethod);
            	pstmt.setString(9, deliveryMethod);

            	pstmt.executeUpdate();

                try (ResultSet keys = pstmt.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new Exception("無法取得訂單編號");
                    }
                    orderId = keys.getInt(1);
                }
            }

            // 儲存選擇商品的訂單明細
            String detailSql =
                "INSERT INTO order_details " +
                "(order_id, product_id, product_name, unit_price, quantity) " +
                "SELECT ?, p.product_id, p.product_name, p.price, c.quantity " +
                "FROM cart c " +
                "JOIN products p ON c.product_id = p.product_id " +
                "WHERE c.member_id = ? AND c.product_id IN (" + placeholders + ")";

            try (PreparedStatement pstmt = conn.prepareStatement(detailSql)) {

                pstmt.setInt(1, orderId);
                pstmt.setInt(2, memberId);

                for (int i = 0; i < productIds.length; i++) {
                    pstmt.setInt(i + 3, productIds[i]);
                }

                int inserted = pstmt.executeUpdate();

                if (inserted != foundProducts) {
                    throw new Exception("訂單商品明細儲存失敗");
                }
            }

            // 只刪除已結帳的商品
            String deleteSql =
                "DELETE FROM cart WHERE member_id = ? " +
                "AND product_id IN (" + placeholders + ")";

            try (PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {

                pstmt.setInt(1, memberId);

                for (int i = 0; i < productIds.length; i++) {
                    pstmt.setInt(i + 2, productIds[i]);
                }

                pstmt.executeUpdate();
            }

            // 完成交易
            conn.commit();

            // 儲存訂單編號
            session.setAttribute("last_order_id", orderId);

        } catch (Exception e) {
            // 發生錯誤時取消交易
            conn.rollback();
            throw e;
        }
    }

    response.sendRedirect("orderHistory.jsp");
    return;

} catch (Exception e) {
    out.println("<h3>Checkout Failed</h3>");
    out.println("<p>" + e.getMessage() + "</p>");
}
%>
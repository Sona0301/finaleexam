<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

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
    response.sendRedirect("cart.jsp");
    return;
}

// 取得訂單編號及新狀態
String orderIdParam = request.getParameter("order_id");
String newStatus = request.getParameter("status");

if (orderIdParam == null || newStatus == null) {
    response.sendRedirect("adminOrders.jsp");
    return;
}

int orderId;

try {
    orderId = Integer.parseInt(orderIdParam);
} catch (NumberFormatException e) {
    response.sendRedirect("adminOrders.jsp");
    return;
}

// 只允許指定的訂單狀態
String[] allowedStatuses = {
    "未處理",
    "處理中",
    "已出貨",
    "配送中",
    "已完成"
};

boolean validStatus = false;

for (String status : allowedStatuses) {
    if (status.equals(newStatus)) {
        validStatus = true;
        break;
    }
}

if (!validStatus || orderId <= 0) {
    response.sendRedirect("adminOrders.jsp");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        String sql =
            "UPDATE orders SET status = ? WHERE order_id = ?";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newStatus);
            pstmt.setInt(2, orderId);

            pstmt.executeUpdate();
        }
    }

    response.sendRedirect("adminOrders.jsp");

} catch (Exception e) {
    out.println("<p>Failed to update order status: "
        + e.getMessage() + "</p>");
}
%>
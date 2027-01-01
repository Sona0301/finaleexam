<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
if(!"POST".equals(request.getMethod())){response.sendError(405);return;}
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

try {

    try (Connection conn = openDB()) {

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
    application.log("shop request",e);out.println("<p>暫時無法完成操作，請稍後再試。</p>");
}
%>
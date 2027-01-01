
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer memberId =
        (Integer) session.getAttribute("member_id");

    if (memberId == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    if (!"POST".equalsIgnoreCase(request.getMethod())) {

        response.sendRedirect("member.jsp");
        return;
    }

    String token =
        request.getParameter("csrf_token");

    String expectedToken =
        (String) session.getAttribute("profile_csrf");

    if (expectedToken == null ||
        !expectedToken.equals(token)) {

        response.sendError(403);
        return;
    }

    String fullName =
        request.getParameter("full_name");

    String phone =
        request.getParameter("phone");

    String address =
        request.getParameter("address");

    fullName = fullName == null ? "" : fullName.trim();
    phone = phone == null ? "" : phone.trim();
    address = address == null ? "" : address.trim();

    if (fullName.isEmpty() ||
        fullName.length() > 100 ||
        phone.length() > 30 ||
        address.length() > 255) {

        response.sendRedirect(
            "member.jsp?status=invalid"
        );

        return;
    }

    String sql =
        "UPDATE members "
        + "SET full_name = ?, phone = ?, address = ? "
        + "WHERE member_id = ?";

    try (Connection conn = openDB();
         PreparedStatement ps =
             conn.prepareStatement(sql)) {

        ps.setString(1, fullName);
        ps.setString(2, phone);
        ps.setString(3, address);
        ps.setInt(4, memberId);

        ps.executeUpdate();

        response.sendRedirect(
            "member.jsp?status=success"
        );

    } catch (Exception e) {

        application.log("會員資料修改失敗", e);

        response.sendRedirect(
            "member.jsp?status=error"
        );
    }
%>

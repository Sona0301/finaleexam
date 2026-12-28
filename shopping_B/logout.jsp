
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true" %>

<%
    if ("POST".equalsIgnoreCase(request.getMethod())) {

        session.invalidate();
    }

    response.sendRedirect("login.jsp");
    return;
%>

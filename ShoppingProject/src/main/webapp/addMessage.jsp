<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    request.setCharacterEncoding("UTF-8");

    String content = request.getParameter("content");

    if (content == null || content.trim().isEmpty()) {
%>
        <h3>留言內容不能為空！</h3>
        <a href="board.jsp">返回留言板</a>
<%
    } else {
%>
        <h3>收到你的留言！</h3>
        <p>留言內容：<%= content %></p>
        <a href="board.jsp">返回留言板</a>
<%
    }
%>
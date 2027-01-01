<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" import="java.sql.*,java.util.*" %>
<%@ include file="/WEB-INF/jspf/db.jspf" %>
<%!
Connection openProductConnection() throws SQLException {
 try {
  Connection c=openDB();
  if(c==null)throw new SQLException("Database unavailable");
  return c;
 }catch(SQLException e){throw e;}
 catch(Exception e){throw new SQLException("Database unavailable",e);}
}
boolean productAdmin(Object memberId,Object role){
 return memberId!=null && !memberId.toString().trim().isEmpty() && "admin".equals(role);
}
String esc(String v){
 return v==null?"—":v.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
}
%>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control","no-store");
response.setHeader("Content-Security-Policy","default-src 'none'; style-src 'self' 'unsafe-inline'; img-src 'self'; script-src 'self'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");
%>

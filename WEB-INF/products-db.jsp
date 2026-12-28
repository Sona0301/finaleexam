<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" import="java.sql.*,java.util.*" %>
<%!
// B 若有共用連線方法，請在此回傳新連線，由呼叫者關閉。
Connection openProductConnection() throws SQLException {
 String user=System.getenv("SHOP_DB_USER"), password=System.getenv("SHOP_DB_PASSWORD");
 if(user==null||user.trim().isEmpty()||password==null)throw new SQLException("Missing server database settings");
 String url=System.getenv("SHOP_DB_URL");
 if(url==null||url.isEmpty())url="jdbc:mysql://127.0.0.1:3306/shopping?connectTimeout=5000&socketTimeout=10000";
 try{Class.forName("com.mysql.cj.jdbc.Driver");}
 catch(ClassNotFoundException e){throw new SQLException("Missing JDBC driver",e);}
 return DriverManager.getConnection(url,user,password);
}
// B 的登入流程需由伺服器驗證身分並設定此值，登出時清除。
boolean productAdmin(Object flag){return Boolean.TRUE.equals(flag);}
String esc(String v){
 return v==null?"—":v.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
}
%>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control","no-store");
response.setHeader("Content-Security-Policy","default-src 'none'; style-src 'self' 'unsafe-inline'; img-src 'self'; script-src 'self'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");
%>

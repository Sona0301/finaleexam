<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ include file="/WEB-INF/jspf/basket.jspf" %>
<%@ include file="/WEB-INF/products-stock.jsp" %>
<%
Integer uid=(Integer)session.getAttribute("member_id");
if(uid==null){response.sendRedirect("login.jsp");return;}
if(!"POST".equals(request.getMethod())){response.sendError(405);return;}
String ticket=request.getParameter("ticket");
Object version;
synchronized(session){
 if(ticket==null||!ticket.equals(session.getAttribute("checkoutTicket"))){response.sendRedirect("orderHistory.jsp");return;}
 version=session.getAttribute("checkoutVersion");
 session.removeAttribute("checkoutTicket");session.removeAttribute("checkoutVersion");
}
int orderId;
try(Connection c=openDB()){
 c.setAutoCommit(false);
 try{
  String recipient=requiredText(request.getParameter("recipientName"),100);
  String phone=requiredText(request.getParameter("phoneNumber"),30);
  String addr=requiredText(request.getParameter("address"),255);
  String pay=requiredText(request.getParameter("paymentMethod"),50);
  String delivery=requiredText(request.getParameter("deliveryMethod"),50);
  if(!Arrays.asList("Credit Card","Cash on Delivery").contains(pay)||!Arrays.asList("Home Delivery","Convenience Store").contains(delivery))throw new IllegalArgumentException();
  String[] raw=request.getParameterValues("selectedProducts");
  if(raw==null||raw.length==0||raw.length>500)throw new IllegalArgumentException();
  Set<Integer> ids=new TreeSet<>();for(String id:raw)ids.add(positive(id));
  List<BasketRow> rows=readCart(c,uid,ids,true);
  if(rows.size()!=raw.length||!basketVersion(rows).equals(version))throw new IllegalArgumentException();
  BigDecimal subtotal=BigDecimal.ZERO;
  Map<Integer,Integer> items=new TreeMap<>();
  for(BasketRow r:rows){
   if(!r.available())throw new IllegalArgumentException();
   subtotal=subtotal.add(r.cost());items.put(r.id,r.qty);
  }
  BigDecimal total=subtotal.add(new BigDecimal("70"));
  if(subtotal.signum()<=0||total.compareTo(new BigDecimal("99999999.99"))>0)throw new IllegalArgumentException();
  deductStock(c,items);
  String sql="INSERT INTO orders (member_id,total_amount,shipping_fee,service_fee,status,recipient_name,phone_number,address,payment_method,delivery_method) VALUES (?,?,60,10,'未處理',?,?,?,?,?)";
  try(PreparedStatement ps=c.prepareStatement(sql,Statement.RETURN_GENERATED_KEYS)){
   ps.setInt(1,uid);ps.setBigDecimal(2,total);ps.setString(3,recipient);ps.setString(4,phone);ps.setString(5,addr);ps.setString(6,pay);ps.setString(7,delivery);
   if(ps.executeUpdate()!=1)throw new SQLException();
   try(ResultSet rs=ps.getGeneratedKeys()){if(!rs.next())throw new SQLException();orderId=rs.getInt(1);}
  }
  try(PreparedStatement detail=c.prepareStatement("INSERT INTO order_details(order_id,product_id,product_name,unit_price,quantity) VALUES(?,?,?,?,?)");
      PreparedStatement del=c.prepareStatement("DELETE FROM cart WHERE member_id=? AND product_id=? AND quantity=?")){
   for(BasketRow r:rows){
    detail.setInt(1,orderId);detail.setInt(2,r.id);detail.setString(3,r.title);detail.setBigDecimal(4,r.price);detail.setInt(5,r.qty);
    if(detail.executeUpdate()!=1)throw new SQLException();
    del.setInt(1,uid);del.setInt(2,r.id);del.setInt(3,r.qty);
    if(del.executeUpdate()!=1)throw new SQLException();
   }
  }
  c.commit();
 }catch(Exception e){c.rollback();throw e;}
}catch(Exception e){
 application.log("checkout",e);
 session.setAttribute("cartNote",e instanceof IllegalArgumentException?"庫存不足、資料不完整或商品已變動，請重新確認後再結帳。":"結帳時發生錯誤，請先查看訂單紀錄。");
 response.sendRedirect("cart.jsp");return;
}
session.setAttribute("last_order_id",orderId);
response.sendRedirect("orderDetail.jsp?order_id="+orderId);
%>

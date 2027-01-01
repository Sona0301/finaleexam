<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ include file="/WEB-INF/jspf/basket.jspf" %>
<%
Integer uid=(Integer)session.getAttribute("member_id");
if(uid==null){response.sendRedirect("login.jsp");return;}
String[] raw=request.getParameterValues("selectedProducts");
if(!"POST".equals(request.getMethod())||raw==null||raw.length==0||raw.length>500){response.sendRedirect("cart.jsp");return;}
List<BasketRow> rows;BigDecimal subtotal=BigDecimal.ZERO;
try(Connection c=openDB()){
 Set<Integer> ids=new TreeSet<>();for(String id:raw)ids.add(positive(id));
 rows=readCart(c,uid,ids,false);
 if(rows.size()!=raw.length)throw new IllegalArgumentException();
 for(BasketRow r:rows){if(!r.available())throw new IllegalArgumentException();subtotal=subtotal.add(r.cost());}
}catch(Exception e){
 session.setAttribute("cartNote","請重新確認勾選商品的庫存與數量。");response.sendRedirect("cart.jsp");return;
}
String ticket=UUID.randomUUID().toString();
session.setAttribute("checkoutTicket",ticket);
session.setAttribute("checkoutVersion",basketVersion(rows));
%>
<!doctype html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>確認訂單｜CHAPHANG</title><link rel="stylesheet" href="shop.css"></head><body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>
<h1>確認訂單</h1>
<form action="checkout.jsp" method="post">
<input type="hidden" name="csrf" value="<%=shopToken%>"><input type="hidden" name="ticket" value="<%=ticket%>">
<section class="panel">
<%for(BasketRow r:rows){%>
<input type="hidden" name="selectedProducts" value="<%=r.id%>">
<p class="line"><span><%=hx(r.title)%> × <%=r.qty%></span> <b>NT$ <%=r.cost()%></b></p>
<%}%>
<hr><p>商品小計 NT$ <%=subtotal%>　運費 NT$ 60　手續費 NT$ 10</p>
<strong>應付總額 NT$ <%=subtotal.add(new BigDecimal("70"))%></strong></section>
<section class="panel">
<label>收件人<input name="recipientName" required maxlength="100" autocomplete="name"></label>
<label>電話<input name="phoneNumber" type="tel" required maxlength="30" autocomplete="tel"></label>
<label>收件地址或取貨門市<input name="address" required maxlength="255"></label>
<label>付款方式 <select name="paymentMethod" required><option value="Cash on Delivery">貨到付款</option><option value="Credit Card">信用卡（模擬）</option></select></label>
<label>配送方式 <select name="deliveryMethod" required><option value="Home Delivery">宅配</option><option value="Convenience Store">超商取貨</option></select></label>
<p class="muted">課堂模擬交易，請使用測試資料。送出後會建立訂單並扣除庫存。</p>
<div class="line"><a href="cart.jsp">回購物車</a><button>確認送出訂單</button></div></section>
</form></body></html>

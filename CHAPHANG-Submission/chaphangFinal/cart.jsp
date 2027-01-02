<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ include file="/WEB-INF/jspf/basket.jspf" %>
<%
Integer uid=(Integer)session.getAttribute("member_id");
if(uid==null){response.sendRedirect("login.jsp");return;}
List<BasketRow> rows;
try(Connection c=openDB()){rows=readCart(c,uid,null,false);}
catch(Exception e){application.log("cart",e);response.sendError(503);return;}
Object note=session.getAttribute("cartNote");session.removeAttribute("cartNote");
%>
<!doctype html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>購物車｜CHAPHANG</title><link rel="stylesheet" href="shop.css"></head><body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>
<h1>購物車</h1>
<%if(note!=null){%><p class="notice" role="status"><%=hx(note)%></p><%}%>
<%if(rows.isEmpty()){%><p class="panel">購物車目前沒有商品。 <a href="products.jsp">前往選購</a></p><%}else{%>
<form id="pay" method="post" action="checkoutForm.jsp"><input type="hidden" name="csrf" value="<%=shopToken%>"></form>
<%for(BasketRow r:rows){%>
<article class="panel line">
<div><label><input form="pay" type="checkbox" name="selectedProducts" value="<%=r.id%>" data-cents="<%=r.cost().movePointRight(2).longValueExact()%>" <%=r.available()?"checked":"disabled"%>> <strong><%=hx(r.title)%></strong></label>
<small>NT$ <%=r.price%> ／ <%=!r.active?"已下架":r.available()?"庫存 "+r.stock:"庫存不足，剩餘 "+r.stock+" 件"%></small></div>
<form method="post" action="updateCart.jsp">
<input type="hidden" name="csrf" value="<%=shopToken%>"><input type="hidden" name="product_id" value="<%=r.id%>">
<input aria-label="<%=hx(r.title)%> 數量" name="quantity" type="number" min="1" max="<%=r.stock%>" required value="<%=r.qty%>">
<button <%=r.active&&r.stock>0?"":"disabled"%>>更新</button>
<button class="soft" formnovalidate formaction="removeFromCart.jsp">移除</button></form>
<strong>NT$ <%=r.cost()%></strong></article><%}%>
<div class="line"><form action="clearCart.jsp" method="post" onsubmit="return confirm('確定清空購物車？')"><input type="hidden" name="csrf" value="<%=shopToken%>"><button class="soft">清空購物車</button></form>
<output id="sum"></output><button form="pay" id="go">前往結帳</button></div>
<p class="muted">修改數量後請按「更新」。只結帳已勾選的商品，另收運費 NT$ 60 和手續費 NT$ 10。</p>
<script>
const boxes=[...document.querySelectorAll('[name=selectedProducts]')];
function sum(){const t=boxes.filter(b=>b.checked&&!b.disabled).reduce((s,b)=>s+Number(b.dataset.cents),0);
document.querySelector('#sum').textContent='商品小計 NT$ '+(t/100).toLocaleString('zh-TW');document.querySelector('#go').disabled=!t}
document.addEventListener('change',sum);sum();
</script><%}%></body></html>

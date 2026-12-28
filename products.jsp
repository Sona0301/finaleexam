<%@ page pageEncoding="UTF-8" %>
<%@ include file="WEB-INF/products-db.jsp" %>
<%

String q="",category=request.getParameter("category");
String[] words=request.getParameterValues("q");
if(words!=null)for(String w:words)if(!w.trim().isEmpty())q=w.trim();
if(q.length()>100 || (category!=null&&category.length()>50)){response.sendError(400);return;}
int selected=0;
if(request.getParameter("id")!=null){
 try{selected=Integer.parseInt(request.getParameter("id"));if(selected<1)throw new NumberFormatException();}
 catch(NumberFormatException ex){response.sendError(400);return;}
}
boolean detail=selected>0;
String sql="SELECT product_group,product_name,capacity,price,stock,product_id,category,scent,concentration,image,description FROM products p WHERE is_active=1 ";
List<String> params=new ArrayList<>();
if(detail){
 sql+="AND EXISTS (SELECT 1 FROM products d WHERE d.product_id=? AND d.is_active=1 AND (p.product_id=d.product_id OR (d.product_group<>'' AND p.product_group=d.product_group))) ";
 params.add(String.valueOf(selected));
}else{
 if(!q.isEmpty()){
  sql+="AND (LOCATE(?,product_name)>0 OR LOCATE(?,category)>0) ";
  params.add(q);params.add(q);
 }
 if(category!=null&&!category.isEmpty()){sql+="AND category=? ";params.add(category);}
}
sql+="ORDER BY category,product_group,capacity,product_id";
Map<String,List<String[]>> groups=new LinkedHashMap<>();
try(Connection con=openProductConnection();PreparedStatement ps=con.prepareStatement(sql)){
 for(int i=0;i<params.size();i++)ps.setString(i+1,params.get(i));
            try(ResultSet rs=ps.executeQuery()){
                while(rs.next()){
                    String key=rs.getString(1);
                    if(key==null || key.trim().isEmpty()) key="single:"+rs.getInt(6);
                    else key="group:"+key;
                    String[] row=new String[11];
                    for(int i=0;i<row.length;i++) row[i]=rs.getString(i+1);
                    if(!groups.containsKey(key)) groups.put(key,new ArrayList<String[]>());
                    groups.get(key).add(row);
                }
            }

}catch(SQLException ex){response.sendError(503,"Database unavailable");return;}
if(detail&&groups.isEmpty()){response.sendError(404);return;}
%>
<!doctype html>
<html lang="zh-Hant"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>CHAPHANG · 商品系列</title>
<link rel="stylesheet" href="candle.css">
<style>
header h1 a{font-size:28px}
main.container{max-width:1540px;margin:auto}
.grid{grid-template-columns:repeat(auto-fill,minmax(min(244px,100%),1fr));gap:32px 22px}
.card img{height:auto;aspect-ratio:1/1;display:block}
.card h3{margin:10px 0;font-weight:400;font-size:20px}
.card p,details,small,summary,output,label,button,select,input{font:14px/1.6 system-ui}
.card p{color:#726252}details{margin-top:12px;color:#594e42}summary,button{cursor:pointer}
.sidebar{flex-shrink:0}.sidebar label,form label{display:block;margin:0 0 14px}
input,select,button{padding:8px;width:100%;background:#fffcf8;color:#342e26;border:1px solid #d8cebf;border-radius:3px}
.buy{display:flex;align-items:center;justify-content:space-between;margin-top:12px;gap:6px}
.buy select{width:auto}.buy b{font:18px Georgia}.sold{color:#a63216}
.enter{margin:8vh auto;padding:32px;width:min(420px,94%);background:#fffdf9}
.enter h2{font-weight:400;margin:0 0 20px}.enter p{margin-bottom:15px}
.apply-btn{background:#604b38;margin:6px 0 14px}.top{display:flex;align-items:center;justify-content:space-between;padding:16px 6%;gap:10px}
.top a{color:#5a4937}output{display:block;margin-bottom:16px}
@media(max-width:760px){main.container{display:block}.sidebar{width:100%;padding:0;border:0}.filters{display:grid;grid-template-columns:1fr 1fr;gap:0 10px}.top{flex-wrap:wrap}}
[hidden]{display:none!important}.actions{display:flex;gap:12px;align-items:center;justify-content:center;flex-wrap:wrap;margin:14px}a{color:#514332}
.card .open{display:block;margin:14px 0;color:#314839}.add{background:#32493e;color:white}.add:disabled{opacity:.5}
.single{max-width:920px;display:block;margin:auto}.single article{display:grid;grid-template-columns:1fr 1fr;align-items:center;gap:32px}
.single details{padding:15px 0;border-top:1px solid #d9d1c5}.single h3{font-size:30px}
.qty{width:86px;margin:12px}.filters label[hidden]{display:none}
@media(max-width:740px){.single article{display:block}}
</style></head><body>
<header><h1><a href="products.jsp">CHAPHANG</a></h1></header>

<div class="actions"><a href="index.html">首頁</a><a href="products.jsp">全部商品</a>
<a href="products.jsp?category=Fragrance">Fragrance</a><a href="products.jsp?category=Candles">Candles</a>
<a href="products.jsp?category=Home%20Fragrance">Home Fragrance</a><a href="products.jsp?category=Experience">Experience</a>
<a href="cart.html">購物車</a><a href="member.jsp">會員中心</a></div>
<div class="top"><h2><%=detail?"Product":category==null||category.isEmpty()?"Collections":esc(category)%></h2>
<form action="products.jsp" method="get"><input name="q" value="<%=esc(q)%>" placeholder="搜尋全站商品，按 Enter" maxlength="100" aria-label="全站商品搜尋"></form></div>
<main class="container <%=detail?"single":""%>"><aside class="sidebar" <%=detail?"hidden":""%>>
<form id="filters"><label>篩選目前結果<input type="search" id="q" placeholder="商品名稱或分類"></label>
<div class="filters">
<label>系列<select id="category"><option value="">全部系列</option></select></label>
<label>香氣風格<select id="scent"><option value="">全部風格</option></select></label>
<label>濃度<select id="strength"><option value="">全部濃度</option></select></label>
<label>排序<select id="sort"><option value="">預設順序</option><option value="1">價格由低到高</option><option value="-1">價格由高到低</option></select></label>
<label>最低價<input type="number" min="0" id="lo" step="0.01"></label>
<label>最高價<input type="number" min="0" id="hi" step="0.01"></label></div>
<button type="reset" class="apply-btn">清除篩選</button></form></aside>
<section class="products"><output id="count" <%=detail?"hidden":""%> aria-live="polite"></output>
<div class="<%=detail?"":"grid"%>" id="grid">
<% for(List<String[]> group:groups.values()){ %>
<article class="card">
<img alt="" loading="lazy"><div><p class="meta"></p><h3></h3>
<div class="buy"><select aria-label="商品規格">
<% for(String[] r:group){
    String path=r[9];
    if(path==null || !path.matches("([a-zA-Z0-9_-]+/)*[a-zA-Z0-9_. -]+[.](jpg|png|jpeg|webp|gif)")) path="";
%>
<option <%=Integer.toString(selected).equals(r[5])?"selected":""%> value="<%=esc(r[5])%>" data-price="<%=esc(r[3])%>" data-stock="<%=esc(r[4])%>"
 data-name="<%=esc(r[1])%>" data-category="<%=esc(r[6])%>" data-scent="<%=esc(r[7])%>"
 data-strength="<%=esc(r[8])%>" data-image="<%=esc(path)%>" data-desc="<%=esc(r[10])%>"><%=r[2]==null?"單一規格":esc(r[2])+" ml"%></option>
<% } %></select><b></b><small></small></div>
<details <%=detail?"open":""%>><summary>商品介紹</summary><p></p></details>
<% if(detail){ %><label>數量<input class="qty" type="number" value="1" min="1" step="1"></label>
<button class="add">加入購物車</button><output class="result" aria-live="polite"></output>
<% }else{ %><a class="open" href="products.jsp?id=<%=esc(group.get(0)[5])%>">查看商品與選購 →</a><% } %>
</div></article>
<% } %>
</div></section></main>
<script src="products-ui.js"></script>
</body></html>
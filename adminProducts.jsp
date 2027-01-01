<%@ page pageEncoding="UTF-8" import="java.math.BigDecimal" %>
<%@ include file="WEB-INF/products-db.jsp" %>
<%!
String h(String s){
 return s==null?"":s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");
}
String field(String s,int max){
 String v=s==null?"":s.trim();
 if(v.length()>max) throw new IllegalArgumentException("輸入內容過長。");
 return v.isEmpty()?null:v;
}
int number(String s,int min){
 try{int n=Integer.parseInt(s);if(n>=min)return n;}catch(Exception ignored){}
 throw new IllegalArgumentException("請確認容量、編號與庫存為有效整數。");
}
String[] row(ResultSet rs)throws SQLException{
 String[] a=new String[12];
 for(int i=0;i<a.length;i++) a[i]=rs.getString(i+1);
 a[11]=Integer.toString(rs.getInt(12));
 return a;
}
%>
<%
request.setCharacterEncoding("UTF-8");
response.setHeader("Cache-Control","no-store");
String nonce=UUID.randomUUID().toString().replace("-","");
response.setHeader("Content-Security-Policy","default-src 'none'; style-src 'unsafe-inline'; script-src 'nonce-"+nonce+"'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");
if(!productAdmin(session.getAttribute("member_id"),session.getAttribute("role"))){response.sendError(403);return;}
String token=(String)session.getAttribute("adminAToken");
String msg="";
boolean login=false,err=false;
List<String[]> list=new ArrayList<>();
String cols="product_id,product_name,product_group,category,capacity,price,stock,image,scent,concentration,description,is_active";
String[] keys=cols.split(",");
boolean writing="POST".equals(request.getMethod());
if(writing){
 if(token==null || !token.equals(request.getParameter("token"))){response.sendError(403);return;}
 session.removeAttribute("adminAToken");
}
String act=writing?request.getParameter("action"):"list";
try(Connection con=openProductConnection()){
   login=true;
   if(!"list".equals(act)){
    con.setAutoCommit(false);
    try{
     boolean add="add".equals(act);
     int id=add?0:number(request.getParameter("product_id"),1);
     if(!add){
      try(PreparedStatement ps=con.prepareStatement("SELECT "+cols+" FROM products WHERE product_id=? FOR UPDATE")){
       ps.setInt(1,id);
       try(ResultSet rs=ps.executeQuery()){
        if(!rs.next()) throw new IllegalArgumentException("找不到此規格，請重新選取。");
        Map<?,?> old=(Map<?,?>)session.getAttribute("adminARows");
        if(old==null || !Arrays.equals((String[])old.get(String.valueOf(id)),row(rs)))
         throw new IllegalArgumentException("商品或庫存已變更，請依最新資料重新編輯。");
       }
      }
     }
     if("delete".equals(act)){
      if(!"yes".equals(request.getParameter("confirm")))throw new IllegalArgumentException("請先確認刪除。");
      try(PreparedStatement ps=con.prepareStatement("DELETE FROM products WHERE product_id=? AND NOT EXISTS (SELECT 1 FROM order_details WHERE product_id=?)")){
       ps.setInt(1,id);ps.setInt(2,id);
       if(ps.executeUpdate()!=1)throw new IllegalArgumentException("此規格已有訂單，無法刪除。請取消勾選上架後儲存。");
      }
      msg="已刪除規格 #"+id;
     }else if(add || "edit".equals(act)){
      String name=field(request.getParameter("product_name"),100);
      String group=field(request.getParameter("product_group"),50);
      String cat=field(request.getParameter("category"),50);
      String image=field(request.getParameter("image"),255);
      String size=field(request.getParameter("capacity"),10);
      String amount=field(request.getParameter("price"),11);
      if(name==null||group==null||cat==null||image==null||amount==null)throw new IllegalArgumentException("請填妥必填欄位。");
      if(!group.matches("[A-Za-z0-9_-]+"))throw new IllegalArgumentException("分組只能用英數、底線或連字號。");
      if(!image.matches("([a-zA-Z0-9_-]+/)*[a-zA-Z0-9_. -]+[.](jpg|png|jpeg|webp|gif)")) throw new IllegalArgumentException("請使用相對圖片路徑，例如 fragrance.png。");
      if(!amount.matches("[0-9]{1,8}([.][0-9]{1,2})?"))throw new IllegalArgumentException("價格最多八位整數及兩位小數。");
      Integer ml=size==null?null:Integer.valueOf(number(size,1));
      if("Fragrance".equals(cat)&&ml==null)throw new IllegalArgumentException("香水請填容量。");
      if(new BigDecimal(amount).signum()<=0)throw new IllegalArgumentException("單價必須大於零。");
      int stock=number(request.getParameter("stock"),0);
      try(PreparedStatement ps=con.prepareStatement("SELECT product_group,capacity,category FROM products WHERE product_group=? AND product_id<>? FOR UPDATE")){
       ps.setString(1,group);ps.setInt(2,id);
       try(ResultSet rs=ps.executeQuery()){
        while(rs.next()){
         if(!group.equals(rs.getString(1))||!cat.equals(rs.getString(3)))throw new IllegalArgumentException("同組請保持分組大小寫與系列一致。");
         if(ml==null||rs.getString(2)==null||ml.intValue()==rs.getInt(2))throw new IllegalArgumentException("分組與容量重複，請改用其他分組或容量。");
        }
       }
      }
      String set="product_name=?,product_group=?,category=?,capacity=?,price=?,stock=?,image=?,scent=?,concentration=?,description=?,is_active=?";
      String sql=add?"INSERT INTO products SET "+set:"UPDATE products SET "+set+" WHERE product_id=?";
      try(PreparedStatement ps=con.prepareStatement(sql)){
       ps.setString(1,name);ps.setString(2,group);ps.setString(3,cat);ps.setObject(4,ml,Types.INTEGER);
       ps.setBigDecimal(5,new BigDecimal(amount));ps.setInt(6,stock);ps.setString(7,image);
       ps.setString(8,field(request.getParameter("scent"),50));ps.setString(9,field(request.getParameter("concentration"),30));
       ps.setString(10,field(request.getParameter("description"),5000));ps.setInt(11,"1".equals(request.getParameter("is_active"))?1:0);
       if(!add)ps.setInt(12,id);
       ps.executeUpdate();
      }
      msg=(add?"已新增 ":"已儲存 ")+name+(ml==null?"":" · "+ml+" ml");
     }else throw new IllegalArgumentException("操作無效。");
     con.commit();
    }catch(IllegalArgumentException ex){con.rollback();err=true;msg=ex.getMessage();}
    catch(SQLException ex){con.rollback();err=true;msg="寫入失敗，已取消。MySQL "+ex.getErrorCode();if(ex.getErrorCode()==1451)msg="這個規格仍有關聯資料，請改為下架。";}
    
   }
   con.setAutoCommit(true);
   try(PreparedStatement ps=con.prepareStatement("SELECT "+cols+" FROM products ORDER BY product_id DESC");ResultSet rs=ps.executeQuery()){
    while(rs.next())list.add(row(rs));
   }
   Map<String,String[]> snapshot=new HashMap<>();
   for(String[] r:list)snapshot.put(r[0],r);
   session.setAttribute("adminARows",snapshot);
  }
 catch(SQLException ex){login=false;err=true;msg+=" 無法讀取商品，請確認共用資料庫連線。";}
if(session.getAttribute("adminAToken")==null)session.setAttribute("adminAToken",UUID.randomUUID().toString());
token=(String)session.getAttribute("adminAToken");
%>
<!doctype html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>CHAPHANG · 商品後台</title>
<style>
[hidden]{display:none!important}*{box-sizing:border-box}body{margin:0;background:#f7f4ef;color:#302b24;font:15px/1.55 system-ui}
header{border-bottom:1px solid #d9d0c3;padding:20px 5%;display:flex;align-items:center;justify-content:space-between;gap:12px}
header b{letter-spacing:4px;font:22px Georgia;letter-spacing:4px}a{color:#584b40}
main{max-width:1230px;padding:0 4% 64px;margin:auto}h1,h2{font-weight:500;margin:24px 0 14px}
form,section{background:#fffdf9;border:1px solid #e2dbd1;padding:20px;border-radius:8px}
.login{margin:10vh auto;max-width:420px}label{display:block;font-size:14px}input,select,button,textarea{font:inherit;border:1px solid #cec5b9;border-radius:4px;color:inherit;background:white;padding:9px}
input:not([type=checkbox]),select,textarea{width:100%;margin:4px 0 12px}button{cursor:pointer;padding:8px 16px}
button:hover{border-color:#225245}.primary{background:#21493f;color:white}.danger{color:#962d24}button:disabled{opacity:.4;cursor:default}
.layout{display:grid;grid-template-columns:1.35fr 1fr;gap:20px;align-items:start}.pair{display:grid;grid-template-columns:1fr 1fr;gap:12px}
section{min-width:0}.scroll{max-height:76vh;overflow:auto}table{width:100%;border-collapse:collapse;font-size:14px}td,th{padding:12px 6px;text-align:left;border-bottom:1px solid #ebe6dd}th{position:sticky;top:0;background:#ede7de}small{display:block;color:#70665b}tr.active{background:#eef4ef}
.notice{padding:12px;background:#e1eee5}.bad{background:#fbe1dd}footer{display:flex;flex-wrap:wrap;align-items:center;gap:10px}
h2{margin-top:0;font-size:20px}.bar{display:flex;justify-content:space-between;align-items:baseline}
@media(max-width:850px){.layout{display:block}.scroll{max-height:40vh}section{margin-bottom:18px}header b{font-size:17px}td,th{padding:8px 4px}}
</style></head><body>
<header><b>CHAPHANG</b><a href="member.jsp">會員中心</a><a href="adminOrders.jsp">訂單管理</a><a href="products.jsp" target="_blank" rel="noopener">開啟商品頁 ↗</a></header>
<main>
<% if(!msg.isEmpty()){ %><p class="notice <%=err?"bad":""%>"><%=h(msg)%></p><% } %>
<% if(login){ %>
<div class="bar"><h1>商品管理</h1><a href="adminProducts.jsp">重新載入</a></div>
<div class="layout"><section><div class="bar"><h2>全部規格 · <%=list.size()%></h2><button id="new">＋ 新增規格</button></div>
<input type="search" id="search" placeholder="搜尋編號、名稱或分組">
<div class="scroll"><table><thead><tr><th>商品與分組</th><th>價格</th><th>庫存</th><th>操作</th></tr></thead><tbody>
<% for(String[] r:list){ %>
<tr><td><%=h(r[1])%><small>#<%=h(r[0])%> · <%=h(r[2])%> · <%=r[4]==null?"單一規格":h(r[4])+" ml"%></small><%= "1".equals(r[11])?"":"已下架" %></td>
<td><%=h(r[5])%></td><td><%=h(r[6])%></td><td><button class="edit" type="button">編輯</button>
<% for(int i=0;i<keys.length;i++){ %><textarea hidden data-key="<%=keys[i]%>"><%=h(r[i])%></textarea><% } %>
</td></tr><% } %></tbody></table></div></section>
<form method="post" id="editor" autocomplete="off">
<h2 id="title">新增規格</h2>
<input type="hidden" name="token" value="<%=token%>"><input type="hidden" name="product_id">
<label>商品名稱<input name="product_name" required maxlength="100"></label>
<div class="pair"><label>分組代碼<input name="product_group" placeholder="TEST-01" required maxlength="50"></label>
<label>系列<select name="category"><option>Fragrance</option><option>Candles</option><option>Home Fragrance</option><option>Experience</option></select></label></div>
<label>容量（ml，單一規格可留空）<input type="number" name="capacity" min="1"></label>
<div class="pair"><label>價格 NT$<input name="price" type="number" min="0.01" step="0.01" required></label>
<label>庫存<input name="stock" type="number" min="0" required></label></div>
<label>圖片路徑<input name="image" value="fragrance.png" required maxlength="255"></label>
<div class="pair"><label>香氣風格<input name="scent" maxlength="50"></label><label>濃度<input name="concentration" maxlength="30"></label></div>
<label>商品介紹<textarea name="description" rows="2" maxlength="5000"></textarea></label>
<label><input type="checkbox" name="is_active" value="1" checked> 上架此規格</label>
<hr>
<footer><button class="primary" name="action" id="save" value="add">新增商品</button>
<label id="deleteLabel" hidden><input type="checkbox" name="confirm" value="yes"> 確認刪除</label>
<button class="danger" type="submit" name="action" value="delete" id="del" disabled hidden>刪除此規格</button></footer>
</form></div>
<script nonce="<%=nonce%>">
const get=id=>document.getElementById(id),form=get('editor'),f=form.elements;
function openRow(row){
 form.reset();f.namedItem('product_id').value='';
 document.querySelectorAll('tr.active').forEach(t=>t.classList.remove('active'));
 if(row){
  row.classList.add('active');
  row.querySelectorAll('textarea').forEach(t=>{
   const input=f.namedItem(t.dataset.key);
   if(input.type==='checkbox')input.checked=t.value==='1';
   else input.value=t.value;
  });
 }
 get('save').value=row?'edit':'add';
 get('save').textContent=row?'儲存修改':'新增商品';
 get('title').textContent=row?'編輯規格 #'+f.namedItem('product_id').value:'新增規格';
 get('del').hidden=get('deleteLabel').hidden=!row;
 get('del').disabled=true;
 form.scrollIntoView({block:'nearest'});
}
get('new').onclick=()=>openRow(null);
document.querySelectorAll('.edit').forEach(b=>b.onclick=()=>openRow(b.closest('tr')));
get('search').oninput=e=>document.querySelectorAll('tbody tr').forEach(t=>t.hidden=!t.cells[0].textContent.toLowerCase().includes(e.target.value.toLowerCase()));
f.namedItem('confirm').onchange=e=>get('del').disabled=!e.target.checked;
form.onsubmit=e=>{
 if(e.submitter===get('del'))return confirm('確定永久刪除這筆規格？');
 if(f.namedItem('confirm').checked){alert('儲存修改前請先取消勾選「確認刪除」。');return false;}
};
</script>
<% } %></main></body></html>

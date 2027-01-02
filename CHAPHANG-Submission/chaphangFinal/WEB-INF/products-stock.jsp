<%@ page pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,java.util.*" %>
<%!
// C 的結帳 JSP 在同一交易內呼叫。不得使用購物車傳來的價格。
// 呼叫端負責 commit 與 rollback。任何錯誤都必須整筆 rollback。
void deductStock(Connection con,Map<Integer,Integer> items)throws SQLException{
 if(con.getAutoCommit() || items==null || items.isEmpty())throw new SQLException("需要交易及商品明細");
 try(PreparedStatement ps=con.prepareStatement(
  "UPDATE products SET stock=stock-? WHERE product_id=? AND is_active=1 AND stock>=?")){
  for(Integer id:new TreeSet<Integer>(items.keySet())){
   Integer qty=items.get(id);
   if(id<=0 || qty==null || qty<=0)throw new SQLException("無效的購買明細");
   ps.setInt(1,qty);ps.setInt(2,id);ps.setInt(3,qty);
   if(ps.executeUpdate()!=1)throw new SQLException("商品不存在、下架或庫存不足 #"+id,"45000");
  }
 }
}
%>

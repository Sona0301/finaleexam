<%@ include file="/WEB-INF/jspf/shop.jspf" %>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="shop.css">
    <meta charset="UTF-8">
    <title>聯絡我們</title>
</head>
<body>
<%@ include file="/WEB-INF/jspf/nav.jspf" %>

<h1>聯絡我們</h1>
<%if("1".equals(request.getParameter("sent"))){%><p class="notice">已收到您的訊息，謝謝您。</p><%}%>

<form action="submitContact.jsp" method="post">
<input type="hidden" name="csrf" value="<%=shopToken%>">

    <p>
        <label for="customerName">姓名</label>
        <input type="text" name="customerName" id="customerName" maxlength="100" required>
    </p>

    <p>
        <label for="email">Email</label>
        <input type="email" name="email" id="email" maxlength="150" required>
    </p>

    <p>
        <label for="inquiry">詢問內容</label>
        <textarea name="inquiry" id="inquiry" maxlength="5000" rows="6" cols="40" required></textarea>
    </p>

    <button type="submit">送出</button>

</form>

<br>

<a href="index.jsp">回首頁</a>

</body>
</html>
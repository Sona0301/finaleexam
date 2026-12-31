
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Contact Us</title>
</head>
<body>

<h1>Contact Us</h1>

<form action="submitContact.jsp" method="post">

    <p>
        <label>Name:</label><br>
        <input type="text" name="customerName" required>
    </p>

    <p>
        <label>Email:</label><br>
        <input type="email" name="email" required>
    </p>

    <p>
        <label>Inquiry:</label><br>
        <textarea name="inquiry" rows="6" cols="40" required></textarea>
    </p>

    <button type="submit">Submit</button>

</form>

<br>

<a href="index.jsp">Back to Home</a>

</body>
</html>
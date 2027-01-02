<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CHAPHANG · 茶芳</title>
    <link rel="stylesheet" href="mstyle.css">
<style>
.main-nav,.main-nav>div{flex-wrap:wrap;align-items:center;justify-content:center;gap:10px}
.main-nav{position:relative;z-index:5}
.main-nav .search{position:relative;right:auto;gap:0}
.search input,.search>button{font:14px system-ui;padding:8px 12px;border:1px solid #c9c0b2}
.search input{width:165px;background:#fffdf8;color:#372c24;border-radius:4px 0 0 4px}
.search>button{cursor:pointer;border-color:#566044;background:#566044;color:white;border-radius:0 4px 4px 0}
.main-nav .search-panel{top:100%;padding:14px;text-align:left;max-height:52vh;overflow:auto}
.search-panel p{margin:8px 0}.search-panel button{display:block;width:100%;text-align:left}
.header-right{font-size:17px}
@media(max-width:620px){header{padding:12px}header h1{font-size:28px}.header-right{justify-content:center;margin-top:6px}.main-nav a{font-size:15px;margin:0 5px}}
</style></head>

<body>
    <div id="mainpage"></div>
    <div class="p1">
        <header>
                <a href="index.jsp"><h1>CHAPHANG</h1></a>
            <div class="header-right">
                <a href="board.jsp">留言板</a>
                <a href="member.jsp"><%= session.getAttribute("member_id")==null ? "👤 LOGIN" : "My Account" %></a>
                <a href="cart.jsp" aria-label="Cart">🛒</a>
            </div>

            <nav class="main-nav">
                <div>
                    <a href="products.jsp">全部商品</a>
                    <a href="products.jsp?category=Experience" title="Experience" alt="Experience">Experience</a>
                    <a href="products.jsp?category=Fragrance" title="Fragrance" alt="Fragrance">Fragrance</a>
                    <a href="products.jsp?category=Candles" title="Candles" alt="Candles">Candles</a>
                    <a href="products.jsp?category=Home%20Fragrance" title="Home Fragrance" alt="Home Fragrance">Home Fragrance</a>
                </div>

                <form class="search" action="products.jsp" method="get" role="search">
                <input type="search" name="q" maxlength="100" placeholder="搜尋商品" aria-label="搜尋商品">
                    <button type="submit" aria-label="search">
                        <span class="s-glass" aria-hidden="true">搜尋</span>
                    </button>

                    <section class="search-panel" aria-label="搜尋">
                        <p>Styles</p>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F01'">Soft & Romantic</button>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F02'">Fresh & Casual</button>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F03'">Grounded & Intellectual</button>
                        <p>Scent intensity</p>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F02'">Body Mist（1% – 3%）</button>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F01'">Eau de Parfum（15% – 20%）</button>
                        <button type="button" onclick="location.href='products.jsp?group=CH-F03'">Parfum（20% – 30%）</button>
                    </section>
                </form>
            </nav>
        </header>
        <section class="main" aria-label="main">
            <div class="d1">
                <video autoplay muted poster="image/3.png" preload="auto">
                    <source src="1.mp4" type="video/mp4">
                </video>
                <a href="products.jsp?category=Fragrance"><img src="image/4.png" alt="茶芳香氛系列" data-series="香水系列"></a>
                <a href="products.jsp?category=Experience"><img src="image/5.png" alt="茶芳香氛系列" data-series="擴香石系列"></a>
                <a href="products.jsp?category=Candles"><img src="image/3.png" alt="茶芳香氛系列" data-series="香氛蠟燭"></a>
            </div>

            <button id="back">&lt;</button>
            <button id="next">&gt;</button>

            <div class="play">
                <button onclick="change(0)" aria-label="video"></button>
                <button onclick="change(1)" aria-label="frafrance"></button>
                <button onclick="change(2)" aria-label="diy"></button>
                <button onclick="change(3)" aria-label="candles"></button>
            </div>
        </section>
    </div>
    
    <section class="p2">
        <div  class="p2-t">
            <a href="#mainpage" >CHAPHANG</a>
            <a href="#collection">COLLECTIONS</a>
            <a href="news.html"  class="p2-t3" >NEWS</a>
            <a href="#footer">CONTACTS</a>
        </div>
        <div class="p2-m">
            <h1 class="slogan">一葉一方土 一香一世界</h1>
            <a  href="about.html"><h1 class="about">ABOUT</h1></a>
        </div>
    </section>

    <section class="s1" id="collection">
        <h2>CHAPHANG 源於茶，凝於香</h2>
        <a href="products.jsp?category=Experience" class="product">
            <div class="imgb">
                <img src="image/p7.png" alt="香氛體驗" class="s1img">
            </div>
            <p>體驗</p>
        </a>

        <a href="products.jsp?category=Fragrance" class="product">
            <div class="imgb">
                <img src="image/p8.png" alt="香水系列" class="s1img">
            </div>
            <p>香水</p>
        </a>

        <a href="products.jsp?category=Home%20Fragrance" class="product">
            <div class="imgb">
                <img src="image/p9.png" alt="居家香氛" class="s1img">
            </div>
            <p>香氛</p>
        </a>

        <a href="products.jsp?category=Candles" class="product">
            <div class="imgb">
                <img src="image/p10.png" alt="香氛蠟燭" class="s1img">
            </div>
            <p>蠟燭</p>
        </a>
    </section>
    <section class="p3">
        <img src="image/p3.jpg" class="p3img">
        <a href="products.jsp?group=CH-F02"><img src="image/p11.png" class="fra"></a>
        <p class="name">葉露相遇-清晨茶葉的清香</p>
        <div class="border1">
            <a href="products.jsp?category=Fragrance" class="d">香水選購</a>
        </div>
    </section>

    <footer id="footer">
        <h1>Contact us</h1>
        <h4>顧客服務</h4>
        <h4 class="line">__________________</h4>
        <div class="f1">
            <a href="orderHistory.jsp" class="f2"><h5>訂單查詢</h5></a>
            <a href="shipping.html" class="f2"><h5>退換貨與商品條款</h5></a>
			<a href="about.html" class="f2"><h5>關於我們</h5></a>
			<a href="im.html" class="f2"><h5>前端心得</h5></a>
            <a href="contactUs.jsp" class="f2"><h5>聯絡方式</h5></a>
        </div>

        <h2>PAYMENT</h2>
        <h4 class="line2">__________________</h4>
        <div class="f3">
           <img src="image/linepay-logo-tw.png" class="logo">
           <img src="image/visa.jpg" class="logo1">
            <img src="image/visa2.jpg" class="logo2">
        </div>

        <h2 class="follow">FOLLOW US</h2>
        <h4 class="line3">__________________</h4>
        <div class="f4">
            <a href="https://www.instagram.com/cha_phang?fqnt=NXJnZHo5OTVpMnVo&utm_source=qr"><img src="image/ig.png" class="ig"></a>
            <a href="https://www.facebook.com/share/1AU2W6LvJ8/?mibextid=wwXIfr"><img src="image/fb.png" class="fb"></a>
        </div>

        <h3 class="contact">CONTACT US</h3>
        <h4 class="line4">__________________</h4>
        <div class="f5">
            <p>聯絡資訊：<a href="mailto:chaphang@gmail.com?subject=商品詢問&amp;body=您好，我想詢問.....">chaphang@gmail.com</a></p>
            
        </div>
    </footer>

    <section style="background:#FAF5E9; color:#372C24;
                padding:40px 20px; text-align:center;
                position:relative; z-index:6;">

    <h2>NEWSLETTER</h2>

    <p>訂閱電子報，接收品牌最新消息。</p>

    <form method="post" action="subscribe.jsp"
          style="margin:20px auto;">

        <input type="email"
               name="email"
               placeholder="請輸入電子郵件"
               maxlength="100"
               style="padding:12px; width:250px;"
               required>

        <button type="submit"
                style="padding:12px 20px;
                       background:#566044;
                       color:#FAF5E9;
                       border:none;
                       cursor:pointer;">
            Subscribe
        </button>

    </form>

    <%@ include file="/WEB-INF/jspf/counter.jspf" %>

</section>

    <script>
        const d1=document.querySelector(".d1");
        const back =document.querySelector("#back");
        const next =document.querySelector("#next");
        const ad1=document.querySelector(".d1 video");
        const all=d1.children.length;
        let index=0;

        const lines = document.querySelectorAll(".play button");

        function move(){
            d1.style.transform ="translateX("+(-index*100)+"%)";
            back.disabled = index ===0;
            next.disabled = index === all -1;

            if(index===0){
                ad1.play();
            }else{
                ad1.pause();
            }

            for (let i = 0; i < all; i++) {
                if (i === index) {
                    lines[i].classList.add("active");
                } else {
                    lines[i].classList.remove("active");
                }
            }
        }
        next.addEventListener("click",function(){
            if(index<all-1){
                index++;
                move();
            }
        });
        back.addEventListener("click",function(){
            if(index>0){
                index--;
                move();
            }
        });
        move();

        function change(n){
            index=n;
            move();
        }

    </script>
    
</body>

</html>

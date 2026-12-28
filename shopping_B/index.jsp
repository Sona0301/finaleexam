<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ include file="/WEB-INF/jspf/db.jspf" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link rel="stylesheet" href="mstyle.css">
<style>
.b-system-footer {
    background: #FAF5E9;
    color: #372C24;
    padding: 40px 20px;
    text-align: center;

    position: relative;
    z-index: 6;
}

.b-system-footer form {
    margin: 20px auto;
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 10px;
}

.b-system-footer input {
    padding: 12px;
    width: 280px;
    max-width: 100%;
    border: 1px solid #C9C0B2;
}

.b-system-footer button {
    background: #566044;
    color: #FAF5E9;
    border: none;
    padding: 12px 20px;
    cursor: pointer;
}

.b-system-footer p {
    margin: 15px 0;
}
</style>
</head>

<body>
    <div id="mainpage"></div>
    <div class="p1">
        <header>
                <a href="index.jsp"><h1>CHAPHANG</h1></a>
            <div class="header-right">
                <a href="member.jsp">👤 LOGIN</a>
                <a href="cart.html" aria-label="Cart">🛒</a>
            </div>

            <nav class="main-nav">
                <div>
                    <a href="experience.html" title="Experience" alt="Experience">Experience</a>
                    <a href="fragranceHome.html" title="Fragrance" alt="Fragrance">Fragrance</a>
                    <a href="candle.html" title="Candles" alt="Candles">Candles</a>
                    <a href="home-fragrance.html" title="Home Fragrance" alt="Home Fragrance">Home Fragrance</a>
                </div>

                <form class="search" action="search.html" method="get" role="search">
                <input type="search" placeholder="搜尋商品" aria-label="搜尋商品">
                    <button type="submit" aria-label="search">
                        <span class="s-glass" aria-hidden="true">搜尋</span>
                    </button>

                    <section class="search-panel" aria-label="搜尋">
                        <input type="search" name="q" placeholder="搜尋商品" aria-label="搜尋商品">
                        <button type="submit" aria-label="search">
                            <span class="s-glass" aria-hidden="true">搜尋</span>
                        </button>

                        <p>Styles</p>
                        <button type="submit" name="style" value="Romantic">Soft & Romantic</button>
                        <button type="submit" name="style" value="Fresh & Casual">Fresh & Casual</button>
                        <button type="submit" name="style" value="Grounded & Intellectual">Grounded & Intellectual</button>
                        <p>Scent intensity</p>
                        <button type="submit" name="style" value="Body Mist">Body Mist（1% – 3%）</button>
                        <button type="submit" name="style" value="Eau de Parfum">Eau de Parfum（15% – 20%）</button>
                        <button type="submit" name="style" value="Parfum">Parfum（20% – 30%）</button>
                    </section>
                </form>
            </nav>
        </header>
        <section class="main" aria-label="main">
            <div class="d1">
                <video autoplay muted poster="image/3.png" preload="auto">
                    <source src="1 (1).mp4" type="video/mp4">
                </video>
                <a href="fragrance.html"><img src="image/4.png" alt="茶芳香氛系列" data-series="香水系列"></a>
                <a href="diy.html"><img src="image/5.png" alt="茶芳香氛系列" data-series="擴香石系列"></a>
                <a href="candles.html"><img src="image/3.png" alt="茶芳香氛系列" data-series="香氛蠟燭"></a>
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
        <a href="diy.html" class="product">
            <div class="imgb">
                <img src="image/p7.png" alt="香氛體驗" class="s1img">
            </div>
            <p>體驗</p>
        </a>

        <a href="fragrance.html" class="product">
            <div class="imgb">
                <img src="image/p8.png" alt="香水系列" class="s1img">
            </div>
            <p>香水</p>
        </a>

        <a href="home-fragrance.html" class="product">
            <div class="imgb">
                <img src="image/p9.png" alt="居家香氛" class="s1img">
            </div>
            <p>香氛</p>
        </a>

        <a href="candles.html" class="product">
            <div class="imgb">
                <img src="image/p10.png" alt="香氛蠟燭" class="s1img">
            </div>
            <p>蠟燭</p>
        </a>
    </section>
    <section class="p3">
        <img src="image/p3.jpg" class="p3img">
        <a href="fragrence.html"><img src="image/p11.png" class="fra"></a>
        <p class="name">葉露相遇-清晨茶葉的清香</p>
        <div class="border1">
            <a href="fragrence.html" class="d">香水選購</a>
        </div>
    </section>

    <footer id="footer">
        <h1>Contact us</h1>
        <h4>顧客服務</h4>
        <h4 class="line">__________________</h4>
        <div class="f1">
            <a href="process.html" class="f2"><h5>訂單查詢</h5></a>
            <a href="shipping.html" class="f2"><h5>退換貨與商品條款</h5></a>
            <a href="im.html" class="f2"><h5>前端心得</h5></a>
            <a href="email.html" class="f2"><h5>聯絡方式</h5></a>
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
            <p>電話號碼：abcdefghijkl</p>
        </div>
    </footer>

<section class="b-system-footer">

    <h2>NEWSLETTER</h2>

    <p>訂閱電子報，接收品牌最新消息。</p>

    <form method="post" action="subscribe.jsp">

        <input type="email"
               name="email"
               placeholder="請輸入電子郵件"
               maxlength="100"
               aria-label="電子郵件"
               required>

        <button type="submit">Subscribe</button>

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

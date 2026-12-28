# CHAPHANG 商品管理 A 串接說明

這份變更以 finaleexam-main 前端快照為基礎。請先在分支整合。保留現有 candle.css、fragrance.png、experience.png 和 image 目錄。根目錄的 products.jsp、adminProducts.jsp、products-ui.js 與 WEB-INF 內兩個 JSP 放在同一 Tomcat 網站對應位置。backend-A 只供開發參考，部署網站時排除這個目錄。請勿上傳密碼、本機測試頁或驅動程式。

## 資料庫

先在 Workbench 執行 DESCRIBE shopping.products。原始六欄版本才執行 01_products_columns.sql 一次，已有完整 12 欄就跳過。若只有部分欄位，先對照欄位清單。需要初始資料時執行 02_products_seed.sql。預設每個規格庫存 10，已有資料會跳過相同分組和容量，並修正舊版圖片路徑。已刪除的預設商品可能被重新加入。濃度尚未提供，全部空白時隱藏篩選。

## B 的連線及管理員權限

將 shopping_B 內的 JSP 與 WEB-INF 合併至 A 所在的網站根目錄。WEB-INF 要合併內容，保留雙方檔案。不可直接在兩個 Tomcat 應用之間共用 Session。B 提供的快照中只有 db.properties.example，請在各自的本機設定 WEB-INF/db.properties，使用 url、username、password 三個鍵，不要提交此設定檔。這次檢查的快照尚未在登入時存 role，請以 B 更新後的登入及會員資料表為準。A 的查詢使用 JDBC 連線指定的資料庫。

商品頁和管理頁會經由 WEB-INF/products-db.jsp 引用 B 的 /WEB-INF/jspf/db.jspf。openDB() 應提供可由呼叫端自行關閉的 JDBC Connection。這份更新沒有附上 B 的連線檔，整合前請先確認檔案存在，且不含可公開讀取的真實帳密。

建議會員表 members.role 預設為 member。B 驗證登入成功後，將資料庫讀出的 member_id、username、role 寫入 Session。一般使用者不能透過註冊或個人資料設定自己的權限。每次登入都要重新設定角色，登出時清除 Session。管理員帳號由團隊指定。商品後台檢查 member_id 存在且 role 為小寫字串 admin。未登入及一般會員的 GET 和 POST 都應回傳 403，登出時須清除權限。管理員可新增、修改、上下架、刪除單一規格。若已有訂單明細，請下架保留歷史。

## JO 的首頁及商品

frontend.patch 為 index.html 及 cart.html 的差異，請與最新版比對後合併。放進目錄不會自動生效。在乾淨分支的專案根目錄可先執行 git apply --ignore-space-change --check backend-A/frontend.patch，通過後再移除 --check 套用。若發生衝突，依下列規格手動合併。

- 首頁搜尋以 GET 送到 products.jsp，參數 q。分類用 category，值為 Fragrance、Candles、Home Fragrance、Experience。
- 同款用 product_group 合併顯示，商品詳細頁 products.jsp?id=規格編號，30ml 和 50ml 有各自的 product_id、價格與庫存。
- 站內商品搜尋由 JSP 執行參數化 SQL。價格排序、香氣及容量切換由 products-ui.js 處理。前端互動使用 JavaScript，後端使用 JSP。
- 請在 Tomcat 上測試整合後的首頁，GitHub Pages 只適合展示靜態前端。原有會員、訂單等頁面由各自負責人處理。

## C 的結帳

沿用前端 localStorage 的 chapang_cart 和 chapang_checkout。每列攜帶 product_id、qty、name、size、price、image、selected。舊資料若缺 product_id，請清除測試購物車再從新頁面加入。購物車只在同一來源可讀。結帳頁需由 C 把勾選的規格編號和數量送到伺服器，驗證會員、請求來源及重複送單。不可直接信任瀏覽器金額。

1. 在根目錄結帳 JSP 加入 `<%@ include file="WEB-INF/products-stock.jsp" %>`。若在子目錄請調整路徑。
2. 在伺服器驗證正整數，將同一 product_id 的購買數量加總並檢查溢位。items 型別為 Map<Integer,Integer>，鍵為 product_id，值為合計數量。
3. 使用同一 Connection，先 con.setAutoCommit(false)，再依編號順序 SELECT ... FOR UPDATE 取得上架商品價格、名稱及容量，重算總價。將容量一起記入 order_details.product_name，保留歷史規格。
4. 呼叫 deductStock(con, items)，建立 orders 與 order_details，全部成功才 con.commit()。不要另寫第二次扣庫存。捕捉任何例外時 con.rollback()，保留購物車。扣庫存函式遇到下架、不存在或庫存不足會拋出 SQLState 45000。
5. 成功回應後清除已結帳項目。加入購物車時不扣庫存。

## 合併驗收

本機版已測過商品查詢、管理、購物車及單筆扣庫存回滾。共用連線和正式權限尚待整合測試。請另用測試資料庫驗證以下流程。

- 未登入瀏覽商品，普通會員無法直接開啟或提交管理頁，管理員能執行商品維護。
- Slow Moment 50ml 買 2 件，商品小計 1,200。成功後只減少 50ml 庫存 2 件，30ml 不變。重新讀取後仍應保持扣除結果。
- 兩筆商品中第二筆庫存不足時，第一筆扣除也應復原，不能留下訂單。重送同一訂單不能重複扣庫存。

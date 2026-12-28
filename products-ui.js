'use strict';
const byId=id=>document.getElementById(id);
const cards=Array.from(document.querySelectorAll('article.card')).map(el=>{
  const select=el.querySelector('select');
  const options=Array.from(select.options);
  const show=()=>{
    if(!select.selectedOptions.length)return;
    const d=select.selectedOptions[0].dataset;
    const link=el.querySelector('.open');
    if(link)link.href='products.jsp?id='+select.value;
    const add=el.querySelector('.add');
    if(add){
      const qty=el.querySelector('.qty'),result=el.querySelector('.result');
      result.textContent='';qty.value='1';qty.max=d.stock;add.disabled=Number(d.stock)<=0;
      add.onclick=()=>{
        const n=Number(qty.value),id=Number(select.value);
        if(!Number.isInteger(n)||n<1||n>Number(d.stock)){result.textContent='請輸入庫存範圍內的正整數';return;}
        try{
          const cart=JSON.parse(localStorage.getItem('chapang_cart')||'[]');
          const old=cart.find(item=>Number(item.product_id)===id);
          const total=(old?Number(old.qty):0)+n;
          if(!Number.isSafeInteger(total)||total<1||total>Number(d.stock)){result.textContent='加上購物車現有數量已超過庫存';return;}
          const size=select.selectedOptions[0].textContent.trim();
          const item={product_id:id,name:d.name,size:size==='單一規格'?'':size.replace(' ',''),price:Number(d.price),qty:total,image:d.image,selected:true};
          if(old)Object.assign(old,item);else cart.push(item);
          localStorage.setItem('chapang_cart',JSON.stringify(cart));
          result.textContent='已加入購物車，此規格共 '+total+' 件';
        }catch(e){result.textContent='購物車資料無法讀寫，請確認瀏覽器儲存設定。';}
      };
    }
    const image=el.querySelector('img');
    image.hidden=!d.image;
    if(d.image)image.src=d.image;
    image.alt=d.name;
    el.querySelector('h3').textContent=d.name;
    el.querySelector('.meta').textContent=[d.category,d.scent,d.strength].filter(x=>x && x!=='—').join(' · ');
    el.querySelector('b').textContent='NT$ '+Number(d.price).toLocaleString('zh-TW');
    const label=el.querySelector('small');
    label.textContent=Number(d.stock)>0?'庫存 '+d.stock:'售完';
    label.classList.toggle('sold',Number(d.stock)<=0);
    el.querySelector('details p').textContent=d.desc;
  };
  select.onchange=show;
  return {el,select,options,show};
});
const filters=['category','scent','strength'];
for(const id of filters){
  const values=new Set(cards.flatMap(c=>c.options.map(o=>o.dataset[id])));
  for(const v of values)if(v && v!=='—')byId(id).add(new Option(v,v));
  if(byId(id).options.length===1){
    byId(id).parentElement.hidden=true;
    byId(id).options[0].text='尚無資料';
  }
}
function apply(){
  const q=byId('q').value.trim().toLowerCase();
  const lo=Number(byId('lo').value),hi=byId('hi').value===''?Infinity:Number(byId('hi').value);
  const order=Number(byId('sort').value);
  let count=0,total=0;
  for(const c of cards){
    const selected=c.select.value;
    const match=c.options.filter(o=>{
      const d=o.dataset;
      return (d.name+' '+d.category).toLowerCase().includes(q)
        && filters.every(k=>!byId(k).value||byId(k).value===d[k])
        && Number(d.price)>=lo && Number(d.price)<=hi;
    });
    c.el.hidden=!match.length;
    if(!match.length)continue;
    count++;total+=match.length;
    c.select.replaceChildren(...match);
    if(match.some(o=>o.value===selected))c.select.value=selected;
    else c.select.selectedIndex=0;
    c.price=Math.min(...match.map(o=>Number(o.dataset.price)));
    c.show();
  }
  const list=cards.filter(c=>!c.el.hidden);
  if(order)list.sort((a,b)=>order*(a.price-b.price));
  for(const c of list)byId('grid').append(c.el);
  byId('count').textContent=lo>hi?'最低價不能高於最高價':count?count+' 款 · '+total+' 筆規格'+(order?' ／ 依符合條件的最低價排序':''):'沒有符合的商品，請調整條件。';
}
byId('filters').oninput=apply;
byId('filters').onsubmit=e=>{e.preventDefault();apply()};
byId('filters').onreset=()=>setTimeout(apply,0);
apply();

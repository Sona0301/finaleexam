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
      const qty=el.querySelector('.qty');
      qty.value='1';qty.max=d.stock;add.disabled=Number(d.stock)<=0;
      el.querySelector('[name="product_id"]').value=select.value;
      el.querySelector('.reviews').href='showReviews.jsp?product_id='+select.value;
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

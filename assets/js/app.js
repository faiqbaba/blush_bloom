// Scroll reveal
(function(){
  var els=document.querySelectorAll('.reveal');
  if(!('IntersectionObserver' in window)){els.forEach(function(e){e.classList.add('in')});return}
  var io=new IntersectionObserver(function(en){en.forEach(function(x){if(x.isIntersecting){x.target.classList.add('in');io.unobserve(x.target)}})},{threshold:.12});
  els.forEach(function(e){io.observe(e)});
})();
// Gallery filter
document.querySelectorAll('[data-filter]').forEach(function(b){b.addEventListener('click',function(){
  document.querySelectorAll('[data-filter]').forEach(function(x){x.classList.remove('btn-lav');x.classList.add('btn-outline-lav')});
  b.classList.add('btn-lav');b.classList.remove('btn-outline-lav');
  var f=b.dataset.filter;document.querySelectorAll('[data-cat]').forEach(function(i){i.style.display=(f==='all'||i.dataset.cat===f)?'':'none'});
})});
// Confirm dialogs
document.addEventListener('submit',function(e){var m=e.target.dataset.confirm;if(m&&!confirm(m))e.preventDefault()});
// Admin sidebar toggle
var tg=document.getElementById('sidebarToggle');if(tg)tg.addEventListener('click',function(){document.querySelector('.sidebar').classList.toggle('open')});

// Booking: service -> stylists -> date -> slots
(function(){
  var f=document.getElementById('bookForm');if(!f)return;
  var svc=f.querySelector('[name=service_id]'),emp=f.querySelector('[name=employee_id]'),date=f.querySelector('[name=date]'),box=document.getElementById('slots'),base=f.dataset.api,exclude=f.dataset.exclude||0;
  var selected=f.dataset.selected||'';
  function loadEmp(){
    if(!svc.value){emp.innerHTML='<option value="">Select a service first</option>';return}
    fetch(base+'?action=stylists&service_id='+svc.value).then(r=>r.json()).then(function(l){
      var cur=emp.dataset.current||emp.value;
      emp.innerHTML='<option value="">Choose stylist</option>'+l.map(function(s){return '<option value="'+s.id+'"'+(String(s.id)===String(cur)?' selected':'')+'>'+s.name+' - '+s.position+'</option>'}).join('');
      emp.dataset.current='';loadSlots();
    });
  }
  function loadSlots(){
    if(!svc.value||!emp.value||!date.value){box.innerHTML='<span class="text-muted">Select service, stylist and date to see available times.</span>';return}
    box.innerHTML='<span class="text-muted">Checking availability...</span>';
    fetch(base+'?action=slots&service_id='+svc.value+'&employee_id='+emp.value+'&date='+date.value+'&exclude='+exclude).then(r=>r.json()).then(function(l){
      if(!l.length){box.innerHTML='<span class="text-danger">No free slots on this date. Try another day or stylist.</span>';return}
      box.innerHTML='<div class="slot-grid">'+l.map(function(s,i){return '<span><input type="radio" name="start_time" id="s'+i+'" value="'+s.value+'" required'+(s.value===selected?' checked':'')+'><label for="s'+i+'">'+s.label+'</label></span>'}).join('')+'</div>';
    });
  }
  svc.addEventListener('change',function(){emp.dataset.current='';loadEmp()});emp.addEventListener('change',loadSlots);date.addEventListener('change',function(){selected='';loadSlots()});
  if(svc.value)loadEmp();
})();

// Gallery lightbox
(function(){var m=document.getElementById('lb');if(!m||!window.bootstrap)return;var modal=new bootstrap.Modal(m),cur=0;
 function vis(){return Array.prototype.filter.call(document.querySelectorAll('.gal-item'),function(x){return x.closest('[data-cat]').style.display!=='none'})}
 function show(i){var l=vis();if(!l.length)return;cur=(i+l.length)%l.length;var it=l[cur],im=it.querySelector('img');
  var h=im?'':'';document.getElementById('lbImg').src=im?im.src:'';document.getElementById('lbT').textContent=it.dataset.title;document.getElementById('lbS').textContent=it.dataset.sub}
 document.addEventListener('click',function(e){var it=e.target.closest('.gal-item');if(!it||!it.querySelector('img'))return;show(vis().indexOf(it));modal.show()});
 document.getElementById('lbPrev').onclick=function(){show(cur-1)};document.getElementById('lbNext').onclick=function(){show(cur+1)};
 m.addEventListener('keydown',function(e){if(e.key==='ArrowLeft')show(cur-1);if(e.key==='ArrowRight')show(cur+1)});
})();

// Booking: live advance-payment amount
(function(){var box=document.getElementById('advBox'),f=document.getElementById('bookForm');if(!box||!f)return;
 var sel=f.querySelector('[name=service_id]'),pct=parseFloat(box.dataset.pct)||0,cur=box.dataset.cur||'';
 function fmt(n){return cur+' '+Math.round(n).toLocaleString('en-US')}
 function upd(){var o=sel.options[sel.selectedIndex],p=o&&o.dataset.price?parseFloat(o.dataset.price):0;
  document.getElementById('advPrice').textContent=p?fmt(p):'-';document.getElementById('advNow').textContent=p?fmt(Math.round(p*pct)/100):'-';document.getElementById('advRest').textContent=p?fmt(p-Math.round(p*pct)/100):'-'}
 sel.addEventListener('change',upd);upd();
})();

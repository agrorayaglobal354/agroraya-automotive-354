const toggle=document.querySelector('.menu');const nav=document.querySelector('#nav');toggle.addEventListener('click',()=>{const open=nav.classList.toggle('open');toggle.setAttribute('aria-expanded',open?'true':'false')});nav.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>nav.classList.remove('open')));document.querySelector('#year').textContent=new Date().getFullYear();document.querySelector('#quoteForm').addEventListener('submit',e=>{e.preventDefault();const d=new FormData(e.currentTarget);const msg=`Hello AGRO RAYA GLOBAL 354,%0A%0AI would like to request a quotation.%0AName / Company: ${encodeURIComponent(d.get('name'))}%0AContact: ${encodeURIComponent(d.get('contact'))}%0AInquiry type: ${encodeURIComponent(d.get('type'))}%0ARequirements: ${encodeURIComponent(d.get('details'))}`;window.open(`https://wa.me/6289624540503?text=${msg}`,'_blank','noopener')});
// Interactive motorcycle brand catalog selector
document.querySelectorAll('.brand-tile').forEach(button=>{button.addEventListener('click',()=>{const brand=button.dataset.brand;document.querySelectorAll('.brand-tile').forEach(tile=>{const active=tile===button;tile.classList.toggle('active',active);tile.setAttribute('aria-pressed',active?'true':'false')});document.querySelectorAll('.brand-catalog').forEach(panel=>{panel.hidden=panel.id!==`catalog-${brand}`});document.querySelector(`#catalog-${brand}`).scrollIntoView({behavior:'smooth',block:'nearest'})})});

// Product image fallback: show a clear message and a manufacturer/product link if an image cannot load.
document.querySelectorAll('.brand-catalog .model-card img').forEach(img => {
  img.addEventListener('error', () => {
    if (img.dataset.fallbackShown === 'true') return;
    img.dataset.fallbackShown = 'true';
    const card = img.closest('.model-card');
    const panel = img.closest('.brand-catalog');
    const productLink = card ? card.querySelector('.model-link, .source-link') : null;
    const manufacturerLink = panel ? panel.querySelector('.catalog-heading a') : null;
    const targetLink = productLink || manufacturerLink;
    const fallback = document.createElement('div');
    fallback.className = 'image-fallback';
    const message = document.createElement('span');
    message.textContent = 'Image unavailable';
    fallback.appendChild(message);
    if (targetLink && targetLink.href) {
      const link = document.createElement('a');
      link.href = targetLink.href;
      link.target = '_blank';
      link.rel = 'noopener';
      link.textContent = productLink ? 'View official product page' : 'Visit official manufacturer website';
      fallback.appendChild(link);
    }
    img.replaceWith(fallback);
  }, { once: true });
});

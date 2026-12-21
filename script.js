const toggle=document.querySelector('.menu');const nav=document.querySelector('#nav');toggle.addEventListener('click',()=>{const open=nav.classList.toggle('open');toggle.setAttribute('aria-expanded',open?'true':'false')});nav.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>nav.classList.remove('open')));document.querySelector('#year').textContent=new Date().getFullYear();const RFQ_ENDPOINT = 'https://script.google.com/macros/s/AKfycbzS3L9rcyzvbqzoG75XpD2jKi655_2qaQBKvBS6Fm0F-C-UbOi-gcI3450AEhd3D0vaeA/exec';
document.querySelector('#quoteForm').addEventListener('submit', e => {
  e.preventDefault();
  const form = e.currentTarget;
  if (!form.reportValidity()) return;
  const d = new FormData(form);
  if (d.get('website')) return;

  const payload = {
    company: d.get('company'),
    name: d.get('name'),
    country: d.get('country'),
    email: d.get('email'),
    whatsapp: d.get('whatsapp'),
    type: d.get('type'),
    brand: d.get('brand'),
    model: d.get('model'),
    quantity: d.get('quantity'),
    destination: d.get('destination'),
    details: d.get('details'),
    website: d.get('website')
  };

  const fields = [
    ['Company', payload.company],
    ['Contact person', payload.name],
    ['Country', payload.country],
    ['Business email', payload.email],
    ['WhatsApp', payload.whatsapp],
    ['Inquiry type', payload.type],
    ['Brand', payload.brand],
    ['Model / part number', payload.model || 'Not specified'],
    ['Quantity', payload.quantity],
    ['Destination port / city', payload.destination],
    ['Additional requirements', payload.details || 'None']
  ];
  const message = 'Hello AGRO RAYA GLOBAL 354,\\n\\nI have submitted a request for quotation through your website.\\n\\n' +
    fields.map(([key, value]) => key + ': ' + value).join('\\n');
  const whatsappUrl = 'https://wa.me/6289624540503?text=' + encodeURIComponent(message);

  // Send to Apps Script. no-cors is used because Apps Script is on another domain.
  fetch(RFQ_ENDPOINT, {
    method: 'POST',
    mode: 'no-cors',
    headers: { 'Content-Type': 'text/plain;charset=utf-8' },
    body: JSON.stringify(payload)
  }).catch(error => console.error('RFQ submission error:', error));

  window.open(whatsappUrl, '_blank', 'noopener');
  form.reset();
  alert('Your request has been submitted. Please review and send the prepared WhatsApp message to complete your inquiry.');
});

// Interactive motorcycle brand catalog selector
document.querySelectorAll('.brand-tile').forEach(button=>{button.addEventListener('click',()=>{const brand=button.dataset.brand;document.querySelectorAll('.brand-tile').forEach(tile=>{const active=tile===button;tile.classList.toggle('active',active);tile.setAttribute('aria-pressed',active?'true':'false')});document.querySelectorAll('.brand-catalog').forEach(panel=>{panel.hidden=panel.id!==`catalog-${brand}`});document.querySelector(`#catalog-${brand}`).scrollIntoView({behavior:'smooth',block:'nearest'})})});

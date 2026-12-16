import { apiGet, apiPost, addCell, money, showError, showMessage } from './api.js';

// номер товару береться з адреси сторінки (шаблон кладе його в data-id)
const id = document.getElementById('equipment').dataset.id;
const fields = document.getElementById('equipment-fields');
const rentals = document.getElementById('rental-rows');
const button = document.getElementById('deactivate-btn');

function addField(label, value) {
  const dt = document.createElement('dt');
  dt.className = 'col-sm-3';
  dt.textContent = label;
  const dd = document.createElement('dd');
  dd.className = 'col-sm-9';
  dd.textContent = value || '—';
  fields.append(dt, dd);
}

async function load() {
  const e = await apiGet('/api/equipment/' + id);
  document.getElementById('equipment-name').textContent = e.equipment_name;

  fields.innerHTML = '';
  addField('Категорія', e.category_name);
  addField('Бренд / модель', [e.brand, e.model].filter(Boolean).join(' '));
  addField('Ціна за день', money(e.price_per_day));
  addField('Доступно', String(e.available_quantity));
  addField('Стан', e.condition);
  addField('Опис', e.description);
  addField('Активне', e.is_active ? 'так' : 'ні');
  // неактивний товар вдруге деактивувати не можна
  button.disabled = !e.is_active;

  rentals.innerHTML = '';
  for (const r of e.rentals) {
    const row = rentals.insertRow();
    addCell(row, r.order_id);
    addCell(row, r.order_date);
    addCell(row, r.order_status);
    addCell(row, r.customer);
    addCell(row, r.quantity, 'text-end');
    addCell(row, r.rental_days, 'text-end');
    addCell(row, money(r.price_per_day), 'text-end');
    addCell(row, money(r.line_total), 'text-end');
  }
  if (e.rentals.length === 0) {
    const cell = addCell(rentals.insertRow(), 'Прокатів немає', 'text-muted');
    cell.colSpan = 8;
  }
}

button.addEventListener('click', async () => {
  try {
    await apiPost('/api/equipment/' + id + '/deactivate');
    showMessage('Спорядження деактивовано');
    await load();
  } catch (error) {
    showError(error);
  }
});

load().catch(showError);

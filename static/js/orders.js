import { apiGet, apiPost, addCell, money, showError, showMessage } from './api.js';

const filter = document.getElementById('status-filter');
const table = document.getElementById('order-rows');
const form = document.getElementById('item-form');

async function loadOrders() {
  let url = '/api/orders';
  if (filter.value) {
    url += '?status=' + encodeURIComponent(filter.value);
  }
  const orders = await apiGet(url);
  table.innerHTML = '';
  for (const o of orders) {
    const row = table.insertRow();
    addCell(row, o.order_id);
    addCell(row, o.order_date);
    addCell(row, o.order_status);
    addCell(row, o.customer);

    // спорядження в замовленні виводимо списком в одній клітинці
    const list = document.createElement('ul');
    list.className = 'list-unstyled mb-0 small';
    for (const i of o.items) {
      const li = document.createElement('li');
      li.textContent = i.equipment_name + ' × ' + i.quantity + ', ' + i.rental_days + ' дн., '
        + money(i.price_per_day) + '/день';
      list.appendChild(li);
    }
    row.insertCell().appendChild(list);

    addCell(row, money(o.total_price), 'text-end');
  }
}

filter.addEventListener('change', () => loadOrders().catch(showError));

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  const orderId = document.getElementById('order-id').value;
  const equipmentId = document.getElementById('equipment-id').value;
  const body = {
    equipment_id: Number(equipmentId),
    quantity: Number(document.getElementById('quantity').value),
    rental_days: Number(document.getElementById('rental-days').value),
  };
  try {
    await apiPost('/api/orders/' + orderId + '/items', body);
    showMessage('Спорядження №' + equipmentId + ' додано в замовлення №' + orderId);
    // перезавантажуємо список, щоб побачити нову суму замовлення
    await loadOrders();
  } catch (error) {
    showError(error);
  }
});

loadOrders().catch(showError);

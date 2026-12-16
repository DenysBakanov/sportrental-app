import { apiGet, apiPost, addCell, money, showError, showMessage } from './api.js';

const filter = document.getElementById('category-filter');
const table = document.getElementById('equipment-rows');
const form = document.getElementById('category-form');

async function loadCategories() {
  const categories = await apiGet('/api/categories');
  // запам'ятовуємо вибрану категорію, щоб вона не скинулась після оновлення списку
  const selected = filter.value;
  filter.innerHTML = '<option value="">Усі</option>';
  for (const c of categories) {
    filter.add(new Option(c.category_name, c.category_id));
  }
  filter.value = selected;
}

async function loadEquipment() {
  let url = '/api/equipment';
  if (filter.value) {
    url += '?category_id=' + filter.value;
  }
  const items = await apiGet(url);
  table.innerHTML = '';
  for (const e of items) {
    const row = table.insertRow();
    if (!e.is_active) {
      row.className = 'text-muted';
    }
    const link = document.createElement('a');
    link.href = '/equipment/' + e.equipment_id;
    link.textContent = e.equipment_name;
    row.insertCell().appendChild(link);
    addCell(row, e.category_name);
    addCell(row, [e.brand, e.model].filter(Boolean).join(' '));
    addCell(row, money(e.price_per_day), 'text-end');
    addCell(row, e.available_quantity, 'text-end');
    addCell(row, e.is_active ? e.condition : 'Неактивне');
  }
}

filter.addEventListener('change', () => loadEquipment().catch(showError));

// нова категорія через процедуру usp_InsertCategory
form.addEventListener('submit', async (event) => {
  event.preventDefault();
  const body = {
    category_name: document.getElementById('category-name').value,
    description: document.getElementById('category-description').value,
  };
  try {
    const category = await apiPost('/api/categories', body);
    showMessage('Категорію «' + category.category_name + '» додано (№' + category.category_id + ')');
    form.reset();
    // оновлюємо фільтр, щоб там з'явилась нова категорія
    await loadCategories();
  } catch (error) {
    showError(error);
  }
});

loadCategories().catch(showError);
loadEquipment().catch(showError);

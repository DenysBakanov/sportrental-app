import { apiGet, addCell, showError } from './api.js';

const form = document.getElementById('region-form');
const countLine = document.getElementById('employee-count');
const table = document.getElementById('employee-rows');

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  const region = encodeURIComponent(document.getElementById('region').value.trim());
  try {
    // скалярна функція fn_CountEmployeesByRegion
    const count = await apiGet('/api/employees/count?region=' + region);
    // таблична функція fn_EmployeesByRegion
    const employees = await apiGet('/api/employees?region=' + region);

    countLine.textContent = 'Регіон «' + count.region + '»: працівників ' + count.count;
    table.innerHTML = '';
    for (const e of employees) {
      const row = table.insertRow();
      addCell(row, e.last_name + ' ' + e.first_name);
      addCell(row, e.position || '—');
      addCell(row, e.address || '—');
      addCell(row, e.hire_date);
      addCell(row, e.location_name);
    }
  } catch (error) {
    showError(error);
  }
});

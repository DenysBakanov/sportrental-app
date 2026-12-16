// якщо сервер повернув помилку, кидаємо її разом з тим, що він відповів
async function readResponse(response) {
  let data = null;
  try {
    data = await response.json();
  } catch (e) {
    data = null;
  }
  if (!response.ok) {
    throw { status: response.status, data: data };
  }
  return data;
}

export async function apiGet(url) {
  const response = await fetch(url);
  return readResponse(response);
}

export async function apiPost(url, body) {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body || {}),
  });
  return readResponse(response);
}

// повідомлення над сторінкою: зелене (успіх) або червоне (помилка)
export function showMessage(text, type = 'success') {
  const alert = document.createElement('div');
  alert.className = 'alert alert-' + type + ' alert-dismissible fade show';
  alert.textContent = text;

  const close = document.createElement('button');
  close.type = 'button';
  close.className = 'btn-close';
  close.setAttribute('data-bs-dismiss', 'alert');
  alert.appendChild(close);

  const box = document.getElementById('alerts');
  box.innerHTML = '';
  box.appendChild(alert);
}

export function showError(error) {
  console.error(error);
  let text = 'Сталася помилка';
  const data = error ? error.data : null;
  if (data && data.detail) {
    text = data.detail;
    // помилки з БД мають номер (50010, 50013 ...)
    if (data.code) {
      text += ' (код ' + data.code + ')';
    }
  } else if (data) {
    // помилки валідації: { "поле": ["повідомлення"] }
    text = Object.entries(data).map(([field, messages]) => field + ': ' + messages).join('; ');
  }
  showMessage(text, 'danger');
}

export function money(value) {
  return Number(value).toFixed(2);
}

// додає клітинку в рядок таблиці; textContent, щоб дані не вставлялись як HTML
export function addCell(row, text, className) {
  const cell = row.insertCell();
  cell.textContent = text;
  if (className) {
    cell.className = className;
  }
  return cell;
}

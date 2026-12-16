'use strict';
const query = new URLSearchParams(location.search);
for (const id of ['name', 'publisher', 'website', 'server']) {
  document.getElementById(id).textContent = query.get(id) || '';
}

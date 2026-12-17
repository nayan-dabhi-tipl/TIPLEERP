'use strict';
const query = new URLSearchParams(location.search);
document.getElementById('address').textContent = query.get('address') || 'No address is set';
document.getElementById('reason').textContent = query.get('reason') || '';

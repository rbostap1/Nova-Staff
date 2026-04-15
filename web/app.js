const staffHud = document.getElementById('staffHud');
const staffList = document.getElementById('staffList');
const reportModal = document.getElementById('reportModal');
const reportForm = document.getElementById('reportForm');
const reportCategory = document.getElementById('reportCategory');
const reportTitle = document.getElementById('reportTitle');
const reportDetails = document.getElementById('reportDetails');
const reportStatus = document.getElementById('reportStatus');

const categoryOptions = [
  { label: 'Bug', value: 'bug' },
  { label: 'Player Incident', value: 'player_incident' },
  { label: 'Staff Concern', value: 'staff_concern' },
  { label: 'Exploit / Cheating', value: 'exploit' },
  { label: 'Other', value: 'other' }
];

function postNui(eventName, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${eventName}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8'
    },
    body: JSON.stringify(data)
  });
}

function setHidden(element, hidden) {
  element.classList.toggle('hidden', hidden);
}

function renderStaffMembers(staffMembers) {
  staffList.innerHTML = '';

  if (!Array.isArray(staffMembers) || staffMembers.length === 0) {
    const empty = document.createElement('div');
    empty.className = 'empty-state';
    empty.textContent = 'No staff members are online right now.';
    staffList.appendChild(empty);
    return;
  }

  staffMembers.forEach((member) => {
    const row = document.createElement('div');
    row.className = 'staff-row';

    const dot = document.createElement('div');
    dot.className = 'staff-dot';

    const name = document.createElement('div');
    name.textContent = member.name || `Server ID ${member.serverId}`;

    const meta = document.createElement('div');
    meta.className = 'staff-meta';
    meta.textContent = member.serverId ? `ID ${member.serverId}` : '';

    row.appendChild(dot);
    row.appendChild(name);
    row.appendChild(meta);
    staffList.appendChild(row);
  });
}

function populateCategories() {
  reportCategory.innerHTML = '';
  const categories = categoryOptions.length > 0 ? categoryOptions : [{ label: 'Other', value: 'other' }];
  categories.forEach((category) => {
    const option = document.createElement('option');
    option.value = category.value;
    option.textContent = category.label;
    reportCategory.appendChild(option);
  });
}

document.getElementById('closeHud').addEventListener('click', () => {
  postNui('closeHud');
});

document.getElementById('closeReport').addEventListener('click', () => {
  postNui('closeReport');
});

reportForm.addEventListener('submit', (event) => {
  event.preventDefault();

  const payload = {
    category: reportCategory.value,
    title: reportTitle.value.trim(),
    details: reportDetails.value.trim()
  };

  reportStatus.textContent = 'Sending report...';
  postNui('submitReport', payload);
});

window.addEventListener('message', (event) => {
  const { action, visible, staffMembers, message } = event.data || {};

  if (action === 'showStaff') {
    renderStaffMembers(staffMembers);
    setHidden(staffHud, false);
  }

  if (action === 'setHudVisible') {
    setHidden(staffHud, !visible);
  }

  if (action === 'setReportVisible') {
    setHidden(reportModal, !visible);
    if (visible) {
      reportStatus.textContent = '';
      reportTitle.focus();
    }
  }

  if (action === 'setReportCategories' && Array.isArray(event.data.categories) && event.data.categories.length > 0) {
    reportCategory.innerHTML = '';
    event.data.categories.forEach((category) => {
      if (!category || !category.label || !category.value) {
        return;
      }

      const option = document.createElement('option');
      option.value = category.value;
      option.textContent = category.label;
      reportCategory.appendChild(option);
    });
  }

  if (action === 'reportStatus' && message) {
    reportStatus.textContent = message;

    if (message === 'Your report was sent to staff.') {
      reportForm.reset();
      reportCategory.selectedIndex = 0;
    }
  }
});

document.addEventListener('DOMContentLoaded', () => {
  populateCategories();
  setHidden(staffHud, true);
  setHidden(reportModal, true);
});
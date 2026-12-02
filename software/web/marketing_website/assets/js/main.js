const PRODUCT_DATA = {
  node: {
    id: 'node',
    name: 'Rescue Mesh Node',
    category: 'Emergency Device',
    shortCategory: 'Node',
    price: 'Rs. 18,500.00',
    stock: 'Available for pilot deployments',
    tag: 'Flagship Product',
    description: 'A portable emergency communication node with LoRa mesh support, OLED status display, SOS trigger, and low-power field operation designed for disaster-prone areas.',
    highlights: [
      'Multi-hop LoRa mesh communication',
      'Physical SOS trigger for fast emergency alerts',
      'OLED feedback for status and message visibility',
      'Battery-friendly portable field design',
      'Device registration and traceability support',
      'Ideal for community safety pilots and rescue teams'
    ],
    specs: [
      ['Communication', 'LoRa mesh relay + gateway forwarding'],
      ['Display', 'Integrated OLED status display'],
      ['Trigger', 'Dedicated emergency SOS button'],
      ['Use Case', 'Flood/disaster alerts and field coordination'],
      ['Deployment', 'Portable or fixed placement'],
      ['Support', 'Bulk setup and demo assistance available']
    ],
    cta: 'Request a Node Quotation',
    art: 'device'
  },
  antenna: {
    id: 'antenna',
    name: 'LoRa Antenna Replacement',
    category: 'Spare Part',
    shortCategory: 'Antenna',
    price: 'Rs. 2,450.00',
    stock: 'In stock for replacements',
    tag: 'Field Replaceable',
    description: 'A replacement LoRa antenna for maintaining strong signal performance in deployed Rescue Mesh nodes and gateway kits.',
    highlights: [
      'Quick replacement for damaged antennas',
      'Supports reliable long-range communication',
      'Compact and field-friendly form factor',
      'Suitable for maintenance and pilot expansion',
      'Can be bundled with node orders',
      'Useful as a spare in disaster-response kits'
    ],
    specs: [
      ['Part Type', 'LoRa communication antenna'],
      ['Compatibility', 'Rescue Mesh Node and selected gateway builds'],
      ['Use Case', 'Repair, maintenance, or spare stock'],
      ['Installation', 'Easy replacement during servicing'],
      ['Deployment', 'Indoor / sheltered outdoor setup'],
      ['Support', 'Bulk spare-part orders accepted']
    ],
    cta: 'Order Replacement Antenna',
    art: 'antenna'
  },
  oled: {
    id: 'oled',
    name: 'OLED Display Module',
    category: 'Spare Part',
    shortCategory: 'OLED',
    price: 'Rs. 2,950.00',
    stock: 'Limited stock available',
    tag: 'Quick Swap Part',
    description: 'A compact replacement OLED display module used in Rescue Mesh nodes for on-device status feedback and field diagnostics.',
    highlights: [
      'Clear visual status feedback for users',
      'Helps with troubleshooting and field checks',
      'Suitable for repairs and maintenance',
      'Compact integration for node casing',
      'Good option for spare stock management',
      'Supports pilot and academic deployments'
    ],
    specs: [
      ['Part Type', 'OLED status display module'],
      ['Compatibility', 'Rescue Mesh Node display assembly'],
      ['Use Case', 'Display replacement and servicing'],
      ['Visibility', 'Compact readable field display'],
      ['Installation', 'Technician-assisted replacement recommended'],
      ['Support', 'Available for project and institutional orders']
    ],
    cta: 'Ask About OLED Module',
    art: 'screen'
  },
  kit: {
    id: 'kit',
    name: 'Field Maintenance Kit',
    category: 'Support Bundle',
    shortCategory: 'Maintenance Kit',
    price: 'Rs. 6,900.00',
    stock: 'Pre-order bundle',
    tag: 'Recommended Add-on',
    description: 'A practical support bundle with essential replaceable parts and accessories for maintaining Rescue Mesh nodes during active use and pilot rollouts.',
    highlights: [
      'Handy bundle for site maintenance',
      'Reduces downtime in real deployments',
      'Useful for institutions and teams',
      'Supports repair readiness in the field',
      'Can be customized for pilot packages',
      'Ideal for demo, academic, and NGO use'
    ],
    specs: [
      ['Bundle Type', 'Spare and support kit'],
      ['Contents', 'Selected replaceable parts and service items'],
      ['Use Case', 'Field support and project continuity'],
      ['Best For', 'Teams, pilot sites, and institutional buyers'],
      ['Availability', 'Prepared on request'],
      ['Support', 'Custom bundle consultation available']
    ],
    cta: 'Request Maintenance Bundle',
    art: 'kit'
  }
};

function createArt(type) {
  if (type === 'device') {
    return `
      <div class="device-art">
        <div class="device-antenna"></div>
        <div class="device-wave"></div>
        <div class="device-shell"></div>
        <div class="device-oled"></div>
      </div>`;
  }
  if (type === 'antenna') {
    return `
      <div class="part-art">
        <div class="part-stick"></div>
        <div class="part-circle"></div>
      </div>`;
  }
  if (type === 'screen') {
    return `
      <div class="part-art">
        <div class="part-screen"></div>
        <div class="part-base"></div>
      </div>`;
  }
  return `
    <div class="part-art">
      <div class="part-screen"></div>
      <div class="part-circle" style="inset: 18% 34% 44% 34%; border-width: 12px;"></div>
      <div class="part-base"></div>
    </div>`;
}

function updateFooterYear() {
  const yearEls = document.querySelectorAll('[data-current-year]');
  yearEls.forEach((el) => { el.textContent = new Date().getFullYear(); });
}

function setActiveLink() {
  const current = location.pathname.split('/').pop() || 'index.html';
  document.querySelectorAll('.nav-link[data-page]').forEach(link => {
    if (link.getAttribute('data-page') === current) {
      link.classList.add('active');
    }
  });
}

function hydrateProductDetail() {
  const root = document.querySelector('[data-product-detail]');
  if (!root) return;
  const params = new URLSearchParams(location.search);
  const key = params.get('product') || 'node';
  const data = PRODUCT_DATA[key] || PRODUCT_DATA.node;

  document.title = `${data.name} - Rescue Mesh`;
  root.querySelector('[data-name]').textContent = data.name;
  root.querySelector('[data-category]').textContent = data.category;
  root.querySelector('[data-tag]').textContent = data.tag;
  root.querySelector('[data-price]').textContent = data.price;
  root.querySelector('[data-stock]').textContent = data.stock;
  root.querySelector('[data-description]').textContent = data.description;
  root.querySelector('[data-cta]').textContent = data.cta;
  root.querySelector('[data-cta]').href = `contact.html?product=${encodeURIComponent(data.name)}`;
  root.querySelector('[data-art]').innerHTML = createArt(data.art);

  const highlights = root.querySelector('[data-highlights]');
  highlights.innerHTML = data.highlights.map(item => `<li>${item}</li>`).join('');

  const specTable = root.querySelector('[data-specs]');
  specTable.innerHTML = data.specs.map(([label, value]) => `
    <tr>
      <th class="py-3 pe-3 text-secondary fw-semibold">${label}</th>
      <td class="py-3">${value}</td>
    </tr>`).join('');
}

document.addEventListener('DOMContentLoaded', () => {
  updateFooterYear();
  setActiveLink();
  hydrateProductDetail();
});

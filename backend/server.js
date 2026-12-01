const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const PORT = Number(process.env.PORT || 45190);
const DATA_FILE = path.join(__dirname, 'data.json');

function loadData() {
  try {
    if (fs.existsSync(DATA_FILE)) {
      return JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
    }
  } catch (_) {}
  return {
    hub: 'Downtown Hub',
    updatedAt: new Date().toISOString(),
    snapshot: {
      applicantStatus: 'reupload',
      rateWashFoldPerKg: 45,
      rateExpressPerKg: 75,
      rateDryCleanPiece: 160,
      rateBeddingPiece: 220,
    },
    orders: [
      {
        id: '#TF-4082',
        customerName: 'Maya Lin',
        service: 'Wash & Fold · 8 kg',
        totalPhp: 360,
        paymentMethod: 'gcash',
        paymentStatus: 'paid',
        stage: 'delivered',
      },
    ],
    webhooks: [],
  };
}

function saveData(data) {
  data.updatedAt = new Date().toISOString();
  fs.writeFileSync(DATA_FILE, JSON.stringify(data, null, 2));
}

function sendJson(res, status, body) {
  res.writeHead(status, {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, Paymongo-Signature',
  });
  res.end(JSON.stringify(body));
}

function parseBody(req) {
  return new Promise((resolve) => {
    let raw = '';
    req.on('data', (chunk) => (raw += chunk));
    req.on('end', () => {
      try {
        resolve(raw ? JSON.parse(raw) : {});
      } catch (_) {
        resolve({});
      }
    });
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    return sendJson(res, 204, {});
  }

  const url = new URL(req.url, `http://localhost:${PORT}`);
  const db = loadData();

  if (req.method === 'GET' && url.pathname === '/api/health') {
    return sendJson(res, 200, {
      ok: true,
      service: 'tide-fold-api',
      hub: db.hub,
      updatedAt: db.updatedAt,
    });
  }

  if (req.method === 'POST' && url.pathname === '/api/auth/signin') {
    const body = await parseBody(req);
    const token = crypto.randomBytes(24).toString('hex');
    return sendJson(res, 200, {
      ok: true,
      token,
      email: body.email || 'maya.lin@tidefold.app',
      role: body.role || 'customer',
    });
  }

  if (req.method === 'POST' && url.pathname === '/api/otp/send') {
    const body = await parseBody(req);
    const code = String(Math.floor(100000 + Math.random() * 900000));
    return sendJson(res, 200, {
      ok: true,
      channel: body.channel || 'phone',
      target: body.target || '+63 917 555 0194',
      provider: process.env.SEMAPHORE_API_KEY ? 'semaphore-sms' : 'sandbox-otp',
      demoCode: process.env.NODE_ENV === 'production' ? undefined : code,
    });
  }

  if (req.method === 'POST' && url.pathname === '/api/webhooks/payment') {
    const body = await parseBody(req);
    const orderId = body.orderId || body?.data?.attributes?.metadata?.orderId || '#TF-4082';
    const ref = body.referenceId || body?.data?.id || 'pay_webhook';
    db.orders = (db.orders || []).map((o) =>
      o.id === orderId ? { ...o, paymentStatus: 'paid', paymentRef: ref } : o
    );
    db.webhooks = [{ orderId, ref, receivedAt: new Date().toISOString() }, ...(db.webhooks || [])].slice(0, 50);
    saveData(db);
    return sendJson(res, 200, { ok: true, orderId, paymentStatus: 'paid' });
  }

  if (req.method === 'GET' && url.pathname === '/api/state') {
    return sendJson(res, 200, db.snapshot || {});
  }

  if (req.method === 'PUT' && url.pathname === '/api/state') {
    const body = await parseBody(req);
    db.snapshot = { ...(db.snapshot || {}), ...body };
    saveData(db);
    return sendJson(res, 200, { ok: true, updatedAt: db.updatedAt });
  }

  if (req.method === 'GET' && url.pathname === '/api/orders') {
    return sendJson(res, 200, { orders: db.orders || [] });
  }

  if (req.method === 'POST' && url.pathname === '/api/orders') {
    const body = await parseBody(req);
    const order = {
      id: body.id || `#TF-${4095 + (db.orders?.length || 0)}`,
      paymentStatus: body.paymentMethod === 'cod' ? 'due_on_delivery' : 'paid',
      ...body,
      createdAt: new Date().toISOString(),
    };
    db.orders = [order, ...(db.orders || [])];
    saveData(db);
    return sendJson(res, 201, { ok: true, order });
  }

  if (req.method === 'PATCH' && url.pathname.startsWith('/api/orders/')) {
    const orderId = decodeURIComponent(url.pathname.replace('/api/orders/', ''));
    const body = await parseBody(req);
    db.orders = (db.orders || []).map((o) =>
      o.id === orderId ? { ...o, stage: body.stage || o.stage } : o
    );
    saveData(db);
    return sendJson(res, 200, { ok: true, orderId, stage: body.stage });
  }

  return sendJson(res, 404, { ok: false, error: 'Route not found' });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Tide & Fold REST API listening on http://localhost:${PORT}`);
});

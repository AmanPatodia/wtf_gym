const http = require('http');
const crypto = require('crypto');

const port = Number(process.env.PORT || 8080);

function base64url(input) {
  return Buffer.from(JSON.stringify(input)).toString('base64url');
}

function sign(unsigned, secret) {
  return crypto.createHmac('sha256', secret).update(unsigned).digest('base64url');
}

function tokenFor(userId, role) {
  const accessKey = process.env.HMS_APP_ACCESS_KEY;
  const secret = process.env.HMS_APP_SECRET;
  const roomId = process.env.HMS_ROOM_ID;
  const now = Math.floor(Date.now() / 1000);
  const payload = {
    access_key: accessKey || 'local-dev-access-key',
    room_id: roomId || 'local-dev-room',
    user_id: userId,
    role,
    type: 'app',
    version: 2,
    iat: now,
    exp: now + 60 * 60,
    jti: crypto.randomUUID(),
  };
  const header = { alg: 'HS256', typ: 'JWT' };
  const unsigned = `${base64url(header)}.${base64url(payload)}`;
  if (!accessKey || !secret || !roomId) {
    return `${unsigned}.local-dev-signature`;
  }
  return `${unsigned}.${sign(unsigned, secret)}`;
}

const server = http.createServer((request, response) => {
  const url = new URL(request.url, `http://${request.headers.host}`);
  response.setHeader('Access-Control-Allow-Origin', '*');
  response.setHeader('Content-Type', 'application/json');

  if (url.pathname !== '/token') {
    response.writeHead(404);
    response.end(JSON.stringify({ error: 'Use GET /token?userId=&role=' }));
    return;
  }

  const userId = url.searchParams.get('userId');
  const role = url.searchParams.get('role');
  if (!userId || !role) {
    response.writeHead(400);
    response.end(JSON.stringify({ error: 'userId and role are required' }));
    return;
  }

  response.end(JSON.stringify({
    token: tokenFor(userId, role),
    roomId: process.env.HMS_ROOM_ID || 'local-dev-room',
    mode: process.env.HMS_APP_SECRET ? 'signed' : 'local-dev',
  }));
});

server.listen(port, '127.0.0.1', () => {
  console.log(`100ms token server listening on http://localhost:${port}`);
});

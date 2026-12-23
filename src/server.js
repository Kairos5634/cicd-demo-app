const http = require('http');
const { handle } = require('./app');

http.createServer((req, res) => {
  const { status, body } = handle(req.url);
  res.writeHead(status);
  res.end(body);
}).listen(3000);

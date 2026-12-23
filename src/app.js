function handle(url) {
  if (url === '/health') return { status: 200, body: 'OK' };
  if (url === '/') return { status: 200, body: 'Hello from CI/CD' };
  return { status: 404, body: 'Not found' };
}
module.exports = { handle };

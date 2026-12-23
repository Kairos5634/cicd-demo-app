const test = require('node:test');
const assert = require('node:assert');
const { handle } = require('../src/app');

test('health check returns 200', () => {
  assert.strictEqual(handle('/health').status, 200);
});

test('unknown path returns 404', () => {
  assert.strictEqual(handle('/abc').status, 404);
});

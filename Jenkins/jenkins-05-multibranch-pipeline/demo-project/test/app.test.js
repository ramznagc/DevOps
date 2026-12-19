const assert = require('node:assert/strict');
const { getGreeting } = require('../src/index');

assert.equal(getGreeting(), 'Hello from the main branch!');
assert.equal(getGreeting('feature/login'), 'Hello from the feature/login branch!');

console.log('All tests passed.');

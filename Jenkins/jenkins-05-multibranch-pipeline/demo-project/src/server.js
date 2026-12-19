const http = require('http');
const { getGreeting } = require('./index');

const port = Number(process.env.PORT || 3000);

const server = http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8' });
  res.end(getGreeting(process.env.BRANCH_NAME || 'main'));
});

server.listen(port, () => {
  console.log(`Demo app listening on port ${port}`);
});

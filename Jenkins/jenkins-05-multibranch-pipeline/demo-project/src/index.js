function getGreeting(branch = 'main') {
  return `Hello from the ${branch} branch!`;
}

if (require.main === module) {
  console.log(getGreeting(process.env.BRANCH_NAME || 'main'));
}

module.exports = { getGreeting };

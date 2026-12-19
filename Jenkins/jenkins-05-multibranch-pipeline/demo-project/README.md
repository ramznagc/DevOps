# Multibranch Pipeline Demo — Node.js

A small Node.js application for practicing Jenkins Multibranch Pipelines with GitHub.

## Project goals

- Use a GitHub repository as a Jenkins Multibranch Pipeline source.
- Run Node.js checks through a branch-specific Jenkinsfile.
- Practice branch discovery and pull request builds.
- Demonstrate a simple automated test stage.

## Requirements

- Node.js 18+ and npm
- GitHub repository
- Jenkins with GitHub Branch Source plugin
- Jenkins agent with Node.js and npm installed

## Run locally

```bash
npm install
npm test
npm start
```

Open http://localhost:3000 to see the greeting.

## Jenkins Multibranch setup

1. Push this project to a GitHub repository.
2. In Jenkins, create **New Item → Multibranch Pipeline**.
3. Add the GitHub repository under **Branch Sources**.
4. Configure branch and pull request discovery as needed.
5. Set **Script Path** to `Jenkinsfile`.
6. Scan the repository.

Jenkins discovers branches containing a Jenkinsfile and creates child jobs. To practice branch-specific behavior, create feature branches and modify the pipeline or app message on each branch.

## Branch practice

- Create `feature/login`; change the greeting to a login feature message.
- Create `feature/payment`; add a payment-related test.
- Open a pull request targeting `main`.
- Scan the Multibranch Pipeline and inspect branch/PR builds.

## Security

Do not put secrets or access tokens in this repository or its Jenkinsfile. Store credentials in Jenkins Credentials and avoid exposing them to untrusted pull request builds.

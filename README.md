# What are the three main stages of a CI/CD pipeline deployment lifecycle?

1. Proof-of-concept (just get it deployed)
2. Stable (make it safe to collaborate)
3. Enterprise (make it safe to operate).

# What are the four main requirements needed for a basic proof-of-concept CI/CD pipeline?

1. A clean repo on Main branch
2. An S3 bucket with static website hosting
3. An IAM user with programmatic S3 access
4. Repository secrets ready to receive the access pair.

# Why is it beneficial to be willing to do things the wrong way on purpose during the proof-of-concept phase?

Being willing to make mistakes can prevent spending excessive time perfecting a solution before getting it deployed. If you always try to do things perfectly the first time, you can waste time building instead of actually delivering the product. CI/CD should complement the system, not overpower it.

# What are the main steps in a basic proof-of-concept build job?

The main steps are: checkout code, set up Node, run npm CI, run npm run build, and upload artifacts.

# What are the main steps in a basic proof-of-concept deploy job?

The main steps are: download artifacts, configure AWS credentials, run AWS S3 sync, and upload to S3 bucket with public read access.

# Where are GitHub Actions workflow files stored and what format do they use?

Workflow files are stored in the .github/workflows directory and use YAML format. You can name them whatever you want and have multiple files in the directory - GitHub will read and try to run any YAML file in that directory.

# What is the difference between 'on' and 'runs-on' in GitHub Actions workflows?

'on' defines when a workflow will run (the trigger), such as on push to main, on pull request, or on specific branches. 'runs-on' defines where the workflow will run, such as which operating system (Linux, macOS, or Windows)

# What are the three most common trigger types in GitHub Actions and when do they execute?

The three most common triggers are:

1. 'push' - triggers when code is pushed to specified branches
2. 'pull_request' - triggers when a pull request is created (when merged, the code goes to the target branch which then triggers the 'push' trigger)
3. 'workflow_dispatch' - allows manual triggering of the workflow through a button in the GitHub UI.

# Why should CI be considered the source of truth rather than local development environments?

Each CI job runs on a fresh VM with no shared state between jobs, providing a clean build environment every time. This eliminates issues where code works locally but fails in production. CI ensures consistent, reproducible builds that aren't affected by developer-specific machine configurations.

# How are dynamic values and logic expressed in GitHub Actions YAML files?

Dynamic values and logic are expressed using dollar signs with curly braces (${{ }}). Anything within these braces indicates that the YAML has logic - you can include if statements, value evaluations, and access to context variables (like who triggered the run, what ref or change occurred, and from what event). However, for complex logic, it's recommended to write separate bash scripts rather than embedding extensive logic in YAML expressions.

# What is considered the "original sin of CI/CD" in terms of security practices?

Using long-lived AWS keys stored in repository secrets is considered the original sin of CI/CD, as it creates significant security vulnerabilities and makes credentials difficult to audit.

# What security risk exists when storing user access keys in repository secrets?

Anyone with access to the repository could potentially exfiltrate the credentials and use them to perform unauthorized actions within the pipeline.

# What are the main benefits of separating build jobs from deploy jobs in a pipeline?

Separating build from deploy reduces the overall failure rate by isolating concerns, allows redeployment without rebuilding, enables multiple deploy targets to reuse the same build, prevents long build times from affecting quick deployments, and provides better security by restricting when deployment credentials are accessed (because building do not require the same access to AWS as the deploy, so better for security)

# How are artifacts moved between separate build and deploy jobs when each job runs on a fresh runner with no shared file system?

Artifacts are uploaded to GitHub from the build job and then downloaded in the deploy job. The 'needs' keyword declares the dependency ordering between jobs, ensuring the deploy job runs after the build job completes.

# What are the two key characteristics of a protected branch?

A protected branch requires tests to pass successfully before merging, and it prevents users from directly pushing code to it. Both characteristics must be enforced together to be effective.

# What is the purpose of adding an 'engines' section to a package.json file in a Node.js project?

The 'engines' section locks down the Node.js version to specific versions, preventing installation if the engine version is not correct. This ensures consistency across developers and prevents build problems that occur when different team members use different Node.js versions during npm install.
Also add engine-strict=true in .npmrc

# What problem can occur when different developers run npm install on different Node.js versions without version constraints?

When one developer runs npm install on Node 18 or 20 and another runs it on Node 24, new packages may be added unexpectedly, causing inconsistencies in the dependency tree and potential build issues across the team. (too broad)
The problem is that some packages may not get installed if require specific node version, with engine section, we can detect it right away.

# What does the caret (^) symbol mean in a package.json dependency version like "^4.0.0"?

The caret allows npm to install newer versions of the package as long as they are within the same major version range. For example, ^4.0.0 could install 4.1.0 or 4.2.5, but not 5.0.0.

# What does the caret (^) symbol mean in a package.json version specification like ^22.0.0?

The caret (^) allows updates that do not change the left-most non-zero version number. For ^22.0.0, that means any 22.x.x version is allowed, but not 23.0.0 or higher.

# What are the three most common high-level values in a GitHub Actions workflow file?

The three most common high-level values are: name (names the workflow), on (specifies when the workflow triggers), and jobs (contains the logic for CI/CD).

# What happens when multiple jobs are defined in a GitHub Actions workflow without using the 'needs' keyword?

They will run in parallel at the exact same time, since neither job has any dependencies on the other.

# What is the purpose of the 'needs' keyword in a GitHub Actions job, and what condition must be met for dependent jobs to run?

The 'needs' keyword creates dependencies between jobs. A dependent job will only run if the job it needs completes successfully. If the needed job fails, the dependent job will not execute.

# How are GitHub Actions secrets accessed within a workflow file?

Secrets are accessed using expression syntax like secrets.AWS_KEY or secrets.AWS_SECRET_ACCESS_KEY. They are available as top-level variables and don't need to be explicitly assigned or retrieved.

# What is the purpose of GitHub Actions artifacts, and what advantage do they provide in CI/CD pipelines?

Artifacts preserve build outputs that can be shared between jobs or downloaded later. They ensure the same logical unit is used consistently across the pipeline, providing guarantees that the exact same build that was tested is what gets deployed, regardless of different environments.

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

# How long does GitHub Actions retain the output from jobs before wiping it?

GitHub Actions retains job output for approximately 30 days. After that period, the output is deleted, though the job entries themselves remain visible.

# Why is it recommended to build and test CI/CD jobs one at a time rather than all at once?

Building jobs step-by-step allows you to commit, push, and debug each job individually. If you try to do everything at once and something fails, you'll have to debug multiple components simultaneously, which becomes very challenging.

# What are two methods for testing a deployment job in a CI/CD pipeline before merging to the main branch?

1. Use workflow_dispatch to manually trigger the workflow and test it through a dispatch event.
2. Configure the job to run on a feature branch temporarily while testing, though this may have limitations if credentials aren't available outside the main branch.

# In a GitHub Actions workflow file, what does specifying branches: [main] under the push trigger accomplish?

It ensures the workflow only runs when code is pushed to the main branch. Pushes to other branches, such as feature branches, will not trigger the workflow.

# What is the recommended approach when building CI/CD infrastructure in terms of dependency management?

Build components in order of dependency, creating required infrastructure (like S3 buckets) before creating pipelines that depend on them. This sets up for success rather than encountering failures that must be fixed later.

# Why are CI/CD pipelines considered fragile?

Pipelines have many dependencies including shell environment variables, infrastructure resources, and configuration settings. Missing any of these dependencies can cause the pipeline to fail, even if the workflow code itself is correct.

# What is the purpose of versioning in AWS S3 buckets?

Versioning keeps previous versions of files when new versions are uploaded, allowing you to revert files to earlier versions if needed. This is particularly helpful for static front-end websites when you need to quickly fix a problem by rolling back to a previous version.

# What is the purpose of index.html and error.html when hosting a static website on AWS S3?

The index.html file is required as the entry point to the application - you must have this file. The error.html file is optional and provides a custom error page; if not provided, S3 will display a generic Amazon error page (like a 403 forbidden) instead.

# What is the difference between AWS access keys and secret access keys in terms of security?

Access keys are not considered secrets in the same way as secret access keys because they cannot be used to access the AWS platform on their own. The secret access key must be kept confidential because when combined with an access key, it provides authentication to access AWS resources. Both components are needed for programmatic access, but the secret access key is the more sensitive credential that actually grants access through the door.

# What AWS policy provides limited scope access specifically for S3 operations without granting broader AWS permissions?

The Amazon S3 Full Access policy provides access to S3 buckets and operations without allowing the creation of other AWS resources like virtual machines or Kubernetes clusters. This is a middle-ground approach that limits potential damage compared to administrator access while still enabling full S3 functionality.

# In GitHub Actions, what are the two types of secrets that can be configured, and how do they differ?

GitHub supports organizational-level secrets and repository-level secrets. Organizational-level secrets are shared across all repositories in an organization, while repository-level secrets are isolated to a specific repository. If both types exist with the same name, the repository secret will override the organizational one.

# Why is it recommended to always download the CSV file when creating AWS access keys?

It's recommended to always download the CSV file because AWS only shows the secret access key once during creation. If you forget or lose the credentials, having them saved in the CSV file in your downloads directory can save you from having to regenerate new keys. This is a safety practice regardless of how confident you are in remembering the credentials.

# What are the two AWS configurations required to make an S3 bucket publicly accessible for hosting a website?

First, you must disable "Block all public access" for the bucket. Second, you must add a bucket policy that explicitly allows public GetObject operations on the bucket's contents. Disabling public access blocking alone is not sufficient.

# What is a key characteristic of well-designed deployment jobs in CI/CD pipelines?

Deployment jobs should be fast and short. Long-running deployment jobs become unreliable, lose trust from developers, and become more of a burden than a feature.

# What are the main disadvantages of a basic CI/CD pipeline that pushes directly to production on every commit?

The main cons include: using long-lived AWS credentials stored as secrets, no code review process, no caching (requiring full reinstalls every time), and no concurrency control to handle simultaneous pushes to the main branch.

# In a GitHub Actions workflow with separate build and deploy jobs, how does the deploy job access the build artifacts?

The deploy job downloads the artifacts that were created and uploaded by the build job. This allows the deployment to be quick since it only needs to retrieve and deploy pre-built assets rather than rebuilding them.

# Why is it important to implement npm caching early in a CI/CD pipeline, even when the initial install time is fast?

As more developers contribute to the project, more packages will be added over time, which will directly impact pipeline performance. Implementing caching early prevents future scenarios where npm installs could take several minutes and waste significant resources and money. If installs take five minutes even with caching, you know there's a deeper problem to address.

# What is the key difference between CI (Continuous Integration) and CD (Continuous Deployment) workflows in terms of when they trigger?

CI workflows trigger on pull requests to validate and integrate code changes before merging, while CD workflows trigger on push to main to build and deploy what's already on the main branch.

# In GitHub Actions, how can workflow logic be shared between multiple workflow files?

By creating a reusable workflow or job definition in a separate YAML file that can be imported and used in multiple other workflow files using the 'uses' keyword. This allows the same job definition to be reused across both CI and CD workflows.

# What are the four phase requirements for implementing the 'stable' phase of a CI/CD pipeline?

1. Have a green pipeline on main branch
2. Create a new branch for pull request demo
3. Use action step debug for debugging in GitHub Actions
4. Implement branch protection settings to block direct pushes to main.

# What are the two main caching approaches available in GitHub Actions for Node.js projects?

1. Using the built-in caching feature with 'setup-node' and setting 'cache: npm', which is specific to Node.js and handles npm dependencies automatically
2. Using 'actions/cache' for dependencies and directories that aren't handled by setup-node - essentially anything the Node ecosystem doesn't already know about or provide caching for.

# What does setting 'ACTIONS_STEP_DEBUG=true' do in GitHub Actions?

It enables detailed debugging output equivalent to 'set -x' in shell scripts. This shows every command that runs within a script, making it easier to debug workflows. However, it should be used cautiously if commands contain secrets, as those would be visible in the output.

# What security considerations should be taken into account when selecting actions from the GitHub Actions marketplace?

Treat actions like third-party dependencies and verify:

1. Avoid newly created actions from unknown developers to prevent supply chain attacks
2. Prefer first-party or well-known company actions
3. Check for recent updates (actions not updated in 3 years may be risky)
4. Consider star count as an indicator of community adoption
5. Review the security advisories tab to ensure the maintainers care about security.

# What is the key difference between composite actions and reusable workflows in GitHub Actions?

Composite actions work at the step level - they wrap a sequence of steps inside a single job.
Reusable workflows work at the job level - they wrap entire jobs into a single file that can be imported and used across multiple repositories.

# What is a critical limitation of local composite actions that must be addressed in the calling workflow?

Local composite actions cannot bootstrap their own checkout. The source code must be checked out in the calling job before the composite action can run, otherwise the workflow will fail because it cannot find the action file.

### GitHub Actions npm Caching — TL;DR

- **What it does:** Reuses downloaded npm packages across workflow runs so CI doesn't re-download everything every time.
- **Short way (`actions/setup-node`):** Set `cache: npm` to handle paths and lockfile hashing automatically.
- **Long way (`actions/cache`):** Manually specify `path: ~/.npm`, an exact `key` (including `hashFiles('**/package-lock.json')`), and optional `restore-keys`.
- **How `restore-keys` works:** It's a **prefix match** (not regex), not a guaranteed "previous hash." If the exact `key` misses, GitHub restores the **most recent** cache starting with that prefix as a head start, then saves a new cache under the exact `key` at the end of the job. without restore-keys, a changed package-lock.json means no cache is restored at all for that run, so the install starts from scratch ("from zero").
- **Trade-off:** Faster installs on lockfile edits and PRs, at the cost of occasional stale/mismatched restores if prefixes are too broad.

# What is the purpose of the cache parameter when setting up Node in a GitHub Actions workflow?

The cache parameter (e.g., cache: npm) enables automatic caching of npm dependencies, making subsequent workflow runs faster by reusing previously downloaded packages instead of re-downloading them each time.

# When using the actions/cache action directly, what is the purpose of the hash in the cache key?

The hash comes from reading the package-lock.json file and turning it into a hash. This ensures that as long as the package-lock doesn't change, the cache will be reused. If the package-lock changes (meaning new packages were installed), there will be a cache miss and the cache will need to be regenerated.

# What advantages does using the setup-node action with cache enabled have over manually using the actions/cache action?

The setup-node action automatically knows how to find your package-lock.json, knows how to look for dependencies, knows how to set it up on the right OS, and handles all the configuration details automatically, making it much simpler than manually configuring the cache action.

# What is the required directory structure for creating a composite action in GitHub Actions?

Composite actions must be organized in a specific structure: a .github/actions directory, then a subdirectory with the action's name (e.g., build-astro), and finally an action.yaml or action.yml file inside that subdirectory. This standardized format is how GitHub identifies something as an action rather than a workflow.

# What are the main structural components of a GitHub Actions composite action file?

A composite action file includes: a name, a description, inputs (parameters that can be passed to the action, which can be optional or required), and a runs section that defines the steps to execute. This differs from workflow files which have jobs and on triggers, whereas actions have inputs and runs (with steps inside runs).

# What are the main structural components of a GitHub Actions composite action file?

Data is passed to composite actions through inputs, which are defined in the action file. When calling the action in a workflow, you use the 'with' keyword followed by the input parameters and their values. Inputs can be marked as optional or required.

# What is the syntax for using a locally-defined composite action in a GitHub Actions workflow?

Use the 'uses' keyword followed by the path: './.github/actions/action-name'. For example: 'uses: ./.github/actions/build-astro'. This references a file path in the current project, as opposed to referencing a repository when using the format 'owner/repo@version'.

# Why must a checkout step occur before running a locally-defined composite action?

The checkout step must run first because the composite action exists in the source code of the repository. Without checking out the source code, the action file itself would not be available to execute. This is only necessary for local composite actions, not for actions referenced from external repositories.

# What is the primary advantage of using reusable workflows in GitHub Actions?

Reusable workflows allow workflows to be centralized in one repository and maintained in a single place, with changes rolling out instantaneously across an entire ecosystem of repositories. This prevents developers from modifying workflow definitions individually and ensures consistency across all repositories.

# What problem do reusable workflows solve for companies with multiple repositories?

Reusable workflows solve the problem of maintaining different pipelines across multiple repositories. They ensure that all repositories follow the exact same steps, standards, and practices by using the same workflow definitions, eliminating inconsistency and reducing maintenance overhead.

# What is a key benefit of centralizing workflow definitions in terms of adding new capabilities?

Centralizing workflow definitions makes it easy to rapidly add new pipelines and capabilities across all repositories simultaneously. For example, security scanning can be added once to the centralized workflow repository and will automatically apply to all repositories using those workflows.

# How do reusable workflows compare to storing actions versus storing complete workflows?

Both actions and workflows can be stored in repositories and referenced by other repositories. Actions are individual steps that can be reused within workflow jobs (like 'actions/download-artifact'). Reusable workflows allow you to reference entire workflow files from another repository, containing complete job definitions with all their steps. Reusable workflows provide a higher level of abstraction, enabling you to centralize entire workflows in one repository and have all other repositories reference them, ensuring consistent standards and practices across your entire ecosystem.

# What problem do reusable workflows solve for organizations with many repositories?

Reusable workflows solve the problem of maintaining consistent CI/CD pipelines across multiple repositories. Instead of having different workflows in each repository that need to be updated individually, all repositories can reference the same centralized workflow definitions, ensuring standardized practices and making updates instantaneous across all projects.

# What is the keyword structure used to make a workflow reusable in GitHub Actions?

A reusable workflow uses 'on: workflow_call' with an 'inputs' section. This structure allows the workflow to be called from other workflows and accept customized input parameters before it runs.

# Why is 'workflow_call' necessary for reusable workflows instead of using 'push' as a trigger?

The 'workflow_call' trigger is necessary because reusable workflows need to accept inputs from the calling workflow. Unlike 'push' events, which are automatic and wouldn't have a source for input values, 'workflow_call' allows a workflow to be invoked by another workflow with customizable parameters

# What is the advantage of using 'pull_request' as a trigger instead of 'push' for CI workflows?

Using 'pull_request' as a trigger instead of 'push' saves resources and money because it prevents the pipeline from running on every push. This is especially beneficial when developers make multiple rapid commits, as it only runs the pipeline when a pull request is opened rather than provisioning resources for each individual push.

# What is the main structural difference between GitHub Actions and GitHub Workflows in terms of their YAML configuration?

Actions use 'runs' as their top-level configuration key, while workflows use 'on'. This is because actions are components that run within workflows, so they don't need to define triggers or job structures. Workflows define when they run ('on') and what jobs they execute.

# What is the difference between using 'on: push' versus 'on: pull_request' for a GitHub workflow trigger?

Using 'on: push' triggers the workflow every time code is pushed to a branch, which can result in multiple pipeline runs. Using 'on: pull_request' restricts the workflow to only run when a pull request is opened or updated, which is more focused and can save resources by preventing unnecessary pipeline runs.

# Why is it important to configure branch protection rules even after GitHub Actions workflows are working and showing green status?

Branch protection rules are necessary because GitHub will allow merging even if CI checks fail. Without branch protection, a green button is misleading - it only indicates that the UI looks good, but failed checks won't actually prevent merging. Branch protection enforces that required status checks must pass before code can be merged.

# What are the two key requirements needed to prevent failed CI checks from being merged into the main branch?

First, enable 'Require a pull request before merging' to prevent direct pushes to main. Second, enable 'Require status checks to pass before merging' and specify which job checks are required. Both settings work together - the first creates the PR requirement, and the second ensures CI must pass before merging.

# How can you specify which GitHub Actions jobs are required to pass before a pull request can be merged?

In the branch protection settings under 'Require status checks to pass before merging', you can type the names of specific jobs or workflows. GitHub will autocomplete and recognize previously run jobs. This allows you to mark certain jobs (like build, test, lint) as required while allowing others to be optional.

# What pattern matching capability exists for branch protection rules, and how might it be used?

Branch protection rules support pattern matching for branch names. Instead of just protecting 'main', you can use patterns like 'feature/', 'bug/', or 'release/\*' to apply different protection policies to different types of branches. This allows customized automation rules based on branch naming conventions.

# What is the risk of pinning GitHub Actions to mutable major version tags?

When actions are pinned to mutable major version tags (like v1 or v2), they automatically receive newer updates within that version. If the action's author releases an update that breaks functionality within that major version, your pipelines can break without any changes to your workflow files, even though you haven't changed anything.

# What are three common security findings that auditors typically identify in CI/CD pipelines?

Long-lived keys, public buckets, and mutable tags. Long-lived keys pose security risks, public buckets should be secured behind authentication, and mutable tags can cause pipeline failures and introduce security vulnerabilities since versions can change at any time.

# What is the primary advantage of using OIDC tokens instead of long-lived AWS keys?

OIDC tokens are short-lived (lasting 60-90 seconds or whatever time is needed) and disappear with the pipeline, whereas long-lived keys exist until manually deleted. This reduces security risk by limiting the window of exposure.

# What is the purpose of pinning GitHub Actions to commit SHAs?

Pinning actions to commit SHAs prevents them from changing unexpectedly, which helps ensure pipeline stability and prevents security vulnerabilities from being introduced through action updates.

# Why is concurrency control important in deployment pipelines?

Concurrency control prevents issues when two deployments happen simultaneously. Without it, you cannot guarantee which deployment completes first - a later request may lag or hang, causing uncertainty about which version is actually deployed. Concurrency control pauses one deployment while the other finishes.

# What security risk exists with publicly writable S3 buckets hosting static assets?

If anyone can write to a bucket hosting static assets, malicious actors could upload and execute scripts on your domain. This makes it important to control who can write to and access the bucket.

# What is the purpose of GitHub's wait timer feature for environments?

The wait timer creates a grace period (typically 60 to 90 seconds) before a pipeline actually runs in production. This gives teams time to verify the deployment, perform auditing, or pull the cord to stop the deployment if needed. It acts as a break rather than a queue.

# Which environment should be prioritized first when implementing OIDC trust policies in enterprise settings?

Production should always be prioritized first as it is the most important environment. The OIDC trust policy should be bound to the production environment principle, meaning credentials will only be trusted if working in the production environment.

# How does OIDC (Open ID Connect) enable secure communication between GitHub and cloud providers like AWS?

OIDC creates a trust agreement between platforms without requiring credential storage. When a GitHub pipeline runs, it contacts AWS to check for a policy matching the repo and organization. If the policy matches, AWS provides a token. This eliminates the need to generate and store long-lived credentials manually.

# What are the key security benefits of using OIDC for GitHub Actions deployments to AWS?

1. Keys never sit in GitHub
2. Tokens are short-lived (expire in about an hour)
3. Trust policies follow least privilege principles at the principal level
4. Leaked workflow files from another repo can't mint credentials
5. Policies are scoped to specific repos and environments, preventing cross-boundary token usage.

# When using CloudFront as a CDN in front of S3, what additional step is needed during deployment to ensure new files are served immediately?

The deployment job needs to invalidate the cache on the CDN. This ensures that new files immediately start being served instead of cached versions, making it a proper deployment process rather than just uploading files to a bucket.

# What is SHA pinning in GitHub Actions workflows and why is it important?

SHA pinning means using a specific Git SHA hash instead of a version tag (like V4) when referencing actions. This prevents the action from automatically updating to newer versions, which is important because a publisher could re-point a version tag to malicious code overnight, and the workflow interface won't notify you of the change.

# What does setting permissions to an empty object (empty brackets) accomplish in a GitHub Actions workflow?

It implements a denial-by-default permissions model that overwrites all default permissions and wipes them out. This means the pipeline has no permissions unless explicitly granted, preventing accidental actions like unintended commits to the repository.

```
permissions: {}

jobs:
  deploy:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4
```

# How can concurrency settings in GitHub Actions workflows help save money?

By configuring concurrency to cancel previous pipeline runs when new ones start, you avoid provisioning duplicate resources. For example, if a developer pushes two commits in succession, without concurrency controls you might provision double the virtual machines or resources, wasting money on outdated pipeline runs.

# How do you configure a GitHub Actions workflow to use environment-specific settings and protection rules?

Add an "environment" key to the job definition in the workflow YAML file with the environment name as the value (e.g., environment: prod). The workflow will then inherit the environment-specific settings configured in GitHub's Settings > Environments section, such as required reviewers, wait timers, and deployment protection rules.

# What are the two key pieces of information needed to establish an OIDC trust relationship between GitHub Actions and AWS?

The identity provider URL (GitHub's token service URL) and the audience value 'STS.Amazon.AWS'. These are configured in AWS when setting up the OIDC identity provider to establish the trust relationship with GitHub Actions.

# In AWS IAM, what three GitHub-specific conditions can be used to control when a token is granted for OIDC authentication?

GitHub organization, GitHub repository, and the specific branch (e.g., main branch). These are configured as conditions in the IAM trust policy for the web identity. The token is only granted when all three conditions match the incoming authentication request from GitHub Actions.

# What is the relationship between GitHub Environments and deployment protection rules?

GitHub Environments allow you to configure deployment protection rules such as required reviewers (including specific reviewers), wait timers, and preventing self-review. When you add an environment to a workflow job, that job automatically inherits all the environment-specific settings and protection rules.

# Step-by-step OIDC authentication flow

`https://altf4.blog/blog/2024-03-03-using-iam-the-secure-way-in-github-actions/ `

Here is the complete, step-by-step authentication flow from the moment your GitHub Actions job starts to the moment it deploys to AWS—using the example from the article (`my-cool-org/my-cool-site`, `main` branch, role `my-cool-site-gha-deploy`):

---

### Phase 1: One-time Setup (What you configure in AWS)

Before any workflow runs, you establish the trust rules in AWS:

1. **Register the Identity Provider:** You add `[https://token.actions.githubusercontent.com](https://token.actions.githubusercontent.com)` as an OIDC provider with the audience set to `sts.amazonaws.com` (and grab its thumbprint).
2. **Create the IAM Role:** You create `my-cool-site-gha-deploy` with a **trust policy** that says: _"Allow whoever presents a valid token issued by token.actions.githubusercontent.com proving they are from my-cool-org/my-cool-site on branch main with audience sts.amazonaws.com to assume this role."_

---

### Phase 2: Runtime Auth (What happens on every `git push` to `main`)

1. **Workflow starts with permission:** Your GitHub Actions job has `id-token: write` in its `permissions` block, which allows it to ask GitHub's OIDC server for a signed identity token.
2. **Job requests a token from GitHub:** The [`aws-actions/configure-aws-credentials@v4`](https://github.com/aws-actions/configure-aws-credentials) action runs and asks GitHub's OIDC provider (`[https://token.actions.githubusercontent.com](https://token.actions.githubusercontent.com)`) for an ID token with `aud` set to `sts.amazonaws.com`.
3. **GitHub mints and signs the JWT:** GitHub creates a JSON Web Token (JWT) containing claims about the running job—including:

- `iss` (Issuer): `[https://token.actions.githubusercontent.com](https://token.actions.githubusercontent.com)`
- `aud` (Audience): `sts.amazonaws.com`
- `sub` (Subject): `repo:my-cool-org/my-cool-site:ref:refs/heads/main`
  GitHub cryptographically signs this token with its private key and hands it to the job.

4. **Job sends the token to AWS STS:** The action sends an `AssumeRoleWithWebIdentity` request to AWS Security Token Service (`sts.amazonaws.com`), passing two things:

- The **Role ARN** (`arn:aws:iam::123456789012:role/my-cool-site-gha-deploy`)
- The **signed GitHub JWT**

5. **AWS verifies the signature:** AWS checks the `iss` URL (`[https://token.actions.githubusercontent.com](https://token.actions.githubusercontent.com)`), fetches GitHub's public signing keys, and verifies the token's signature to prove GitHub really issued it and nobody tampered with it.
6. **AWS checks the Audience and Trust Policy:**

- Does `aud` match `sts.amazonaws.com`? Yes.
- Does `sub` match the role's trust policy (`my-cool-org/my-cool-site` on `main`)? Yes.
  _(If the job ran from a different repo or a feature branch, AWS stops right here and denies access.)_

7. **AWS issues temporary credentials:** Satisfied, AWS STS generates a short-lived set of credentials (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`) and returns them to the GitHub Actions runner.
8. **Deployment runs:** `aws-actions/configure-aws-credentials@v4` exports those temporary credentials into the runner's environment. Your next step (`aws s3 sync ...`) automatically uses them to deploy—and once they expire shortly afterward, they become completely useless.

# What are the two required values needed to set up an OpenID Connect (OIDC) provider in AWS IAM?

1. The provider URL (https://token.actions.githubusercontent.com)
2. The audience value (sts.amazonaws.com).
   These values are used to establish trust between GitHub and Amazon for authentication.

# Why should IAM roles be created separately for each repository when using OIDC with GitHub Actions?

Each repository should have its own IAM role to minimize attack surface. If multiple repositories share the same role, they all have the same access permissions. This means changing access for one repository would affect all others sharing that role, and a compromised repository could access resources intended for other repositories.

# When creating a web identity role in AWS IAM for GitHub Actions OIDC, what scoping parameters can be specified to limit when credentials are provided?

When creating a web identity role for GitHub Actions, you specify: 1) The identity provider (token.actions.githubusercontent.com), 2) The audience (sts.amazonaws.com), 3) GitHub organization or username, 4) Repository name, and optionally 5) Branch name. While repository and branch are marked as optional in the AWS interface, specifying them increases security by limiting credential access to specific repositories and branches rather than the entire organization.

# What is the purpose of the trust policy in an AWS IAM role configured for OIDC?

The trust policy defines the conditions under which a role can be assumed. For OIDC with GitHub Actions, it specifies that the role can only be assumed when the request comes from the GitHub Actions OIDC provider, matches the specified token audience (STS), and comes from the specified repository/organization/branch.

# When configuring AWS credentials in GitHub Actions with OIDC, what parameter replaces the need for AWS access keys and secret keys?

The 'role-to-assume' parameter is used instead of AWS access keys and secret keys. This parameter takes the ARN (Amazon Resource Name) of the IAM role that should be assumed, allowing temporary credentials to be generated through OIDC authentication.

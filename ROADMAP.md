# Terraform learning roadmap (interview-oriented, developer-side depth)

Goal: as a senior tech lead / architect, be able to answer interview questions where Terraform provisions the AWS infrastructure for Spring Boot microservices running on EKS. The framing is "I provision a service's infrastructure with Terraform and deploy it via Helm through a CI/CD pipeline", not "I'm a Terraform expert".

How to use: pick the next unchecked item and run `/learn terraform <item>`.

Legend: `[x]` learned and can use / explain / debug it · `[ ]` not started

Estimated total: ~37-45 hrs, about 5-6 weekends. Destroy everything at the end of each session (the EKS control plane bills hourly even when idle).

## The Depth Rule (applies to every item)
Stop when you can: (1) **use** it, (2) **explain** it in one sentence, (3) **debug** a basic failure with it.

If you catch yourself reading about provider internals, writing a reusable module library, designing org-wide state layouts, or building policy engines, you have gone too deep. Close the tab, move to the next item. Each item lists a **Stop here** boundary; respect it.

## Principles
- **Developer-side, not platform-side.** Multi-account landing zones, module registries and org-wide standards are out of scope. If an interviewer probes past this line: "That's more in the platform team's domain; my focus is provisioning and owning the infrastructure for my services."
- **Read before you write.** For big things (EKS, VPC), read and understand a community module's inputs and outputs rather than authoring from scratch.
- **Real AWS personal account, always destroy.** Cost discipline is part of the skill.
- **Stack under test:** the same 3-service Spring Boot stack from the Kubernetes roadmap (`api-gateway`, `order-service`, `payment-service`) is the target workload from Phase 4 on.
- **Never commit state, `.tfvars` with secrets, or credentials.** Add `.gitignore` for `*.tfstate*` and `.terraform/` in Phase 1.
- **Retrieval over memorisation.** Explain out loud, unscripted.

---

## Phase 1: Core syntax and single-resource provisioning (5-6 hrs)
Hand-written HCL, local state, one provider.

- [x] **HCL building blocks**: `resource`, `variable`, `output`, `locals`, `data`. Declarative: you describe desired state, Terraform computes the diff.
    - Concept → Code (`main.tf`, `variables.tf`, `outputs.tf`) → Experiment (change a variable default, re-plan) → Summary (one line per block type).
    - Stop here: complex expressions, dynamic blocks, custom functions beyond basics.
- [x] **Core workflow**: `init` (downloads providers), `plan` (diff), `apply`, `destroy`, `output`. Run `fmt` and `validate`.
    - Experiment: edit a tag and re-plan (in-place `~`); change the AMI and note the destroy/recreate (`-/+`).
    - Stop here: `-target`, `-parallelism`, debug logging.
- [x] **Provider and version pinning**: `required_providers`, `required_version`, the `.terraform.lock.hcl` file (commit it).
    - Stop here: multiple providers (Azure, GCP), provider aliases, provider config beyond region + profile.
- [x] **First resources**: S3 bucket, EC2 instance, security group, IAM role.
    - Stop here: data sources beyond a basic VPC lookup; Terraform Cloud / HCP (don't sign up); `for_each`/`count` (Phase 3).
- [x] **Reading plan output**: `+`, `~`, `-`, `-/+`, "forces replacement". Read every line before applying.
    - Stop here: JSON plan output, `terraform show -json`.

✅ **Action item:** provision S3 + EC2 + security group on your personal AWS account. Read the full plan, apply, destroy, and confirm cleanup in the console. New GitHub repo with a 5-line README: what you built and what it cost.
- [ ] Action item done

## Phase 2: State management (5-6 hrs)
The interview differentiator.

- [x] **Why state exists**: maps config to real resources. Local state is unsafe for teams (no locking, secrets in plaintext, easily lost).
    - Experiment: open the local `terraform.tfstate` and read it (don't edit). Delete a resource in the console, run `plan`, watch Terraform detect it.
    - Stop here: state file format internals.
- [x] **Remote backend and locking**: S3 backend stores state; locking prevents concurrent applies.
    - Note: Terraform 1.10+ supports native S3 locking (`use_lockfile`) and DynamoDB locking is being deprecated. Learn the S3-native approach first, know the S3 + DynamoDB pattern because older codebases use it. Verify against current docs.
    - Experiment: run `apply` in two terminals at once and observe the lock error.
    - Stop here: workspaces (know the concept, skip hands-on), state migration between backends beyond the one-time move from local, split-state strategies, HCP remote state.
- [x] **State commands**: `state list / show / rm / mv`.
    - Stop here: `state pull / push`.
- [x] **Import**: bring an existing resource under Terraform. Workflow: write the resource block → `terraform import` → `plan` until zero changes.
    - Stop here: bulk import tooling, generated config.
- [x] **Forcing recreation and refresh**: `plan/apply -replace=<addr>` (replaces deprecated `taint`) and `-refresh-only` (replaces deprecated `refresh`).
    - Stop here: manual state surgery.
- [x] **Resource identity**: why changing some fields forces destroy + recreate, and how to spot it in the plan before applying.
    - Stop here: provider schema internals.
- [x] **Secrets and state**: state can contain sensitive values in plaintext, so lock down the bucket (encryption, access, versioning). Mark outputs `sensitive`.
    - Stop here: Vault integration, KMS key policy design.

✅ **Action item:** migrate Phase 1 to the remote S3 backend. Create an EC2 instance in the console, import it, run `plan` and confirm no changes. Document the import command and the locking behaviour in the README.
- [ ] Action item done

## Phase 3: Modules and reusability (8-10 hrs)

- [x] **Module anatomy**: a folder with `variables.tf`, `main.tf`, `outputs.tf`. Root module calls child modules via `module` blocks (`source`, `version`, inputs).
    - Code: extract `network` (VPC, subnets, SGs) and `compute` (EC2, IAM). Wire network outputs into compute inputs.
    - Stop here: nesting deeper than 2 levels, publishing to a registry, platform-style module libraries.
- [x] **`for_each` over environments**: one instance per map key (dev, staging). Know when `count` vs `for_each` (stable addresses for named things).
    - Experiment: add a third key (only the new env is planned); remove one (only that env is destroyed).
    - Stop here: dynamic blocks, nested `for` expressions beyond simple maps.
- [x] **Dependencies**: implicit vs explicit (`depends_on`), the dependency graph (`terraform graph`).
    - Stop here: graph internals, ordering edge cases.
- [x] **Lifecycle**: `prevent_destroy`, `create_before_destroy`. When each protects you.
    - Experiment: add `prevent_destroy` to a resource and try to destroy it.
    - Stop here: `ignore_changes` in depth, `replace_triggered_by`.
- [x] **Versioning**: pin modules and providers with semver constraints (`~> 5.0` allows what, blocks what). Consume one public community module with a pinned version.
    - Stop here: Terratest/Terrascan, `moved`/`import` blocks, Terragrunt.
- [x] **Service-level resources**: add SQS and Secrets Manager to the compute module, since architect roles often expect AWS-service depth too.
    - Stop here: IAM policy design in depth.

✅ **Action item:** refactor Phase 1-2 into the two modules, use `for_each` to bring up dev and staging with a single `apply`. Clean repo structure and a README showing the module tree.
- [ ] Action item done

## Phase 4: Terraform + Kubernetes (10-12 hrs)
Where this meets your Kubernetes roadmap.

- [x] **EKS via a community module**: cluster, node group, IAM roles. Read its inputs and outputs, provision a small cluster, then `aws eks update-kubeconfig` and `kubectl get nodes`.
    - Experiment: inspect the IAM roles it created and explain why each exists.
    - Stop here: authoring EKS from scratch, Karpenter, autoscaling policies, multi-AZ tuning, add-on management.
- [x] **VPC for EKS**: private subnets for nodes, public for load balancers. Use the community VPC module; understand the outputs.
    - Stop here: peering, Transit Gateway, custom CNI.
- [x] **RDS (or Aurora) for your service**: private subnets, subnet group, security group rules. Keep credentials out of code (generated or AWS-managed secret).
    - Experiment: confirm pods can reach it and nothing public can.
    - Stop here: parameter group tuning, read replicas, backup strategy.
- [x] **IRSA role via Terraform**: you already know IRSA from the Kubernetes roadmap. Here, Terraform creates the OIDC trust and IAM role, and the ServiceAccount annotation stays on the K8s side.
    - Stop here: IAM policy design in depth, Pod Identity, K8s RBAC/namespaces/service accounts via Terraform.
- [x] **Exposing the app**: start with a `Service` of type `LoadBalancer` and `curl` the endpoint. Optional stretch: ALB via Ingress needs the AWS Load Balancer Controller (which needs IRSA).
    - Stop here: Gateway API, WAF, TLS certificate automation.
- [x] **The Terraform/Helm boundary**: Terraform provisions infrastructure; Helm/Kustomize deploys workloads. Change a Helm value and upgrade, change a Terraform value and apply, and note which layer each change lives in.
    - Stop here: Terraform `kubernetes` and `helm` providers (know they exist; this is a rabbit hole), GitOps tooling (Argo CD, Flux).

✅ **Action item:** provision EKS + RDS + load balancer via Terraform, deploy your Spring Boot service via Helm, and `curl` it end to end. Repo layout: `infra/` (Terraform), `app/` (Spring Boot + Helm chart), `README.md` with an architecture diagram (ASCII is fine). Destroy afterwards.
- [ ] Action item done

## Phase 5: CI/CD integration (6-8 hrs)

- [x] **PR pipeline**: GitHub Actions on PR runs `init` → `validate` → `tflint` → `plan`. Store the plan as an artifact or PR comment.
    - Experiment: open a PR with a deliberate error and watch it fail.
    - Stop here: Infracost, policy-as-code (OPA, Sentinel, Conftest; know the terms).
- [x] **Apply on merge**: gated `apply` from `main` only, with an environment approval gate.
    - Stop here: multi-stage dev → staging → prod promotion pipelines, drift-detection automation.
- [x] **Credentials via OIDC**: GitHub Actions assumes an AWS role with short-lived credentials instead of stored access keys. The OIDC provider and role can themselves be defined in Terraform.
    - Stop here: IAM policy design in depth.
- [x] **Chaining Terraform to Helm**: `terraform output` feeds a downstream job (for example, the cluster name for `helm upgrade`).
    - Stop here: Terraform Cloud / HCP as the runner, Backstage / IDP integration.

✅ **Action item:** add a GitHub Actions workflow to the Phase 4 repo. PR: `tflint` + `plan`. Merge: `apply`, then `helm upgrade` using Terraform outputs. One repo provisions infra and deploys the app; this is your interview demo. Walk through it in under 2 minutes.
- [ ] Action item done

## Phase 6: Interview rehearsal
Retrieval practice, not new learning.

- [x] **The 10 scenario questions**: answer each in 90 seconds, unscripted, recorded. Structure: "Here's what I'd do → here's why → here's what could go wrong." (Draft questions at the bottom.)
    - Stop here: word-for-word scripts, memorisation.
- [x] **Framing**: "I provision my services' infrastructure with Terraform and deploy via Helm through a CI/CD pipeline." If asked about something skipped: "I haven't used that in production, but I understand it solves X."
    - Stop here: over-claiming.
- [ ] **The "I don't know" protocol**: "I haven't worked with [Terragrunt / Sentinel / Crossplane] in depth. My understanding is that it [one sentence]. In my setup I use [plain modules / PR-gated pipeline / Helm for workloads]."
    - Stop here: bluffing, or "I'll look into it".
- [ ] **Terraform vs alternatives**: one-paragraph comparison with CloudFormation/CDK and Crossplane (portability and ecosystem vs native AWS integration). Be aware that OpenTofu exists as a fork; check its current status before citing it.
    - Stop here: licensing history deep-dives.
- [ ] **Follow-up depth**: if probed past your depth boundary, it is likely a DevOps/Platform-role signal. Redirect politely to the developer side.
    - Stop here: answering a question you explicitly skipped.

✅ **Action item:** all 10 questions answered in 90 seconds each, unscripted, on a recording. If you stumble on one, spend 30 minutes back in that phase, not a full re-learn.
- [ ] Action item done

### The 10 scenario questions (draft, edit freely)
Each is answerable within the depth boundaries above.

1. **New microservice:** walk me through the Terraform setup for a new Spring Boot service on AWS. (Phases 3, 4)
2. **Team state:** how do you manage Terraform state in a team of five? (Phase 2)
3. **Unexpected destroy:** a plan shows a production resource being destroyed. What do you do? (Phases 2, 3)
4. **Console drift:** someone changed a security group in the console. How do you detect and handle it? (Phase 2)
5. **Stuck lock:** an apply crashed and the state is locked. What do you check before forcing an unlock? (Phase 2)
6. **Existing infrastructure:** you inherit resources created by hand. How do you bring them under Terraform? (Phase 2)
7. **Secrets:** how do you keep database passwords and AWS credentials out of code and safe in state? (Phases 2, 4, 5)
8. **Pipeline:** describe the infra pipeline from PR to production, and how you gate applies. (Phase 5)
9. **Boundary:** where does Terraform end and Helm begin for a Spring Boot deployment on EKS? (Phase 4)
10. **Environments:** how do you run dev, staging and prod from the same code with different settings? (Phase 3)
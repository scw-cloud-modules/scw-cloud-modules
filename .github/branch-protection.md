# Branch Protection Configuration

This document describes the branch protection rules for the scw-cloud-modules repository.

## Manual Setup via GitHub UI

Since branch protection rules must be configured through GitHub's UI or API, follow these steps:

### For Repository Administrators

1. Go to: `https://github.com/scw-cloud-modules/scw-cloud-modules/settings/branches`
2. Click "Add branch protection rule"
3. Configure the following rules:

---

## Branch Protection Rule: `main`

| Setting | Value |
|---------|-------|
| Branch name pattern | `main` |
| Require a pull request before merging | ✅ Enabled |
| Require approvals | ✅ Enabled (1 approval) |
| Dismiss stale pull request approvals when new commits are pushed | ✅ Enabled |
| Require status checks to pass before merging | ✅ Enabled |
| Require branches to be up to date before merging | ✅ Enabled |
| Require conversation resolution before merging | ✅ Enabled |
| Include administrators | ✅ Enabled |
| Require linear history | ✅ Enabled |
| Allow force pushes | ❌ Disabled |
| Allow deletions | ❌ Disabled |

### Status Checks Required
- `terraform-validate`
- `terraform-fmt`
- `tflint`
- `test-examples`

---

## Tag Protection Rule: `v*`

| Setting | Value |
|---------|-------|
| Tag pattern | `v*` |
| Restrict who can create matching tags | Organization admins |
| Prevent deletion of matching tags | ✅ Enabled |

---

## Organization Settings (Admin Required)

### Two-Factor Authentication
1. Go to: `https://github.com/organizations/scw-cloud-modules/settings/security`
2. Enable "Require two-factor authentication to join the organization"
3. This protects against account compromise

### Repository Permissions
| Role | Permissions |
|------|-------------|
| Read | View and clone repository |
| Write | Push to non-protected branches, create issues |
| Maintain | Manage repository settings (no delete) |
| Admin | Full access including branch protection |

---

## API-Based Configuration (Alternative)

If you have GitHub CLI installed, you can use:

```bash
# Enable branch protection
gh api \
  --method PUT \
  /repos/scw-cloud-modules/scw-cloud-modules/branches/main/protection \
  -f required_status_checks='{"contexts":["terraform-validate","terraform-fmt","tflint"],"strict":true}' \
  -f required_pull_request_reviews='{"required_approving_review_count":1,"dismiss_stale_reviews":true}' \
  -f enforce_admins=true \
  -f restrictions='{"users":[],"teams":["maintainers"]}'

# Enable tag protection
gh api \
  --method POST \
  /repos/scw-cloud-modules/scw-cloud-modules/branches/v*/protection \
  -f pattern='v*'
```

---

## Repository Ruleset (GitHub Enterprise)

For more advanced control, create a ruleset:

```json
{
  "name": "main-branch-protection",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["refs/heads/main"],
      "exclude": []
    }
  },
  "rules": [
    {"type": "pull_request"},
    {"type": "required_status_checks"},
    {"type": "non_fast_forward"},
    {"type": "deletion"}
  ]
}
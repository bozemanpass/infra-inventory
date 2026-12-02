# Listing cloud accounts, CI usage, and domains

All calls here are reads. Save responses to a scratch directory outside the
inventory repo and summarise from the files.

## Handling credentials

Ask the user to create the credential themselves and put it in a file:

```
mkdir -p ~/.config/inventory
echo 'PROVIDER_TOKEN=...' > ~/.config/inventory/provider.env
chmod 600 ~/.config/inventory/provider.env
```

Load it inside each command and never print it:

```
set -a; . ~/.config/inventory/provider.env; set +a
```

Shell variables do not persist between your commands, so a file is the
reliable way. Record in `cloud.md` where the credential is kept, not its
value.

## DigitalOcean

A read-scoped personal access token works with plain HTTPS:

```
curl -s -H "Authorization: Bearer $TOKEN" "https://api.digitalocean.com/v2/<path>"
```

| Path | Gives |
|---|---|
| `account` | Login email and team |
| `droplets?per_page=200` | VMs: size, region, image, addresses, tags, backup and snapshot ids |
| `kubernetes/clusters`, `databases`, `apps`, `functions/namespaces` | Managed services |
| `volumes`, `snapshots`, `images?private=true` | Storage, snapshots and backups |
| `load_balancers`, `reserved_ips`, `firewalls`, `vpcs` | Networking |
| `domains`, then `domains/<zone>/records?per_page=200` | DNS zones and records |
| `registries` | Container registries and their size |
| `projects`, `account/keys` | Projects and SSH keys |
| `customers/my/balance`, `customers/my/invoices` | Month-to-date and past invoices |
| `customers/my/invoices/<uuid>?per_page=200` | Itemised invoice: every billed resource by name, including deleted ones |
| `actions?per_page=200` | Create and destroy events |

Notes: a powered-off droplet is billed in full. Spaces buckets cannot be
listed with an API token (they need Spaces keys), though the subscription
shows on the invoice. A droplet's backups normally go when it is destroyed;
its snapshots stay and keep costing.

## AWS

Requests are signed, so use the CLI with a named profile. Have the user
create an IAM user with no console password, attach the managed policy named
exactly `ReadOnlyAccess` (filter the policy list by type "AWS managed - job
function" to find it) and optionally `AWSBillingReadOnlyAccess`, create an
access key for CLI use, and run `aws configure --profile inventory`.

```
export AWS_PROFILE=inventory AWS_PAGER=""
aws sts get-caller-identity
aws iam list-account-aliases
aws ec2 describe-regions --query 'Regions[].RegionName' --output text
```

Loop over every enabled region for regional services:

```
aws ec2 describe-instances --region $r
aws ec2 describe-volumes --region $r
aws ec2 describe-snapshots --owner-ids self --region $r
aws ec2 describe-addresses --region $r
aws elbv2 describe-load-balancers --region $r
aws rds describe-db-instances --region $r
aws lambda list-functions --region $r
aws lightsail get-instances --region $r
```

Global services:

```
aws s3api list-buckets
aws s3api get-public-access-block --bucket <name>      # an error means none is set
aws cloudfront list-distributions
aws route53 list-hosted-zones
aws route53 list-resource-record-sets --hosted-zone-id <id>
aws route53domains list-domains --region us-east-1
aws iam list-users
aws iam list-access-keys --user-name <user>
aws iam get-access-key-last-used --access-key-id <id>
aws iam get-account-summary                             # root MFA, root keys
aws ce get-cost-and-usage --time-period Start=<date>,End=<date> \
  --granularity MONTHLY --metrics UnblendedCost --group-by Type=DIMENSION,Key=SERVICE
```

Notes: bucket sizes come from CloudWatch (`AWS/S3`, `BucketSizeBytes`) in the
bucket's own region. Each Cost Explorer call is itself charged a cent. Each
hosted zone has a monthly charge, so dead zones cost money. Domains registered
through Route 53 may show a different registrar of record in public lookups.

## Other providers

The same questions apply everywhere: who is the account, what exists in every
region, what does the bill say, who has access. Prefer a read-only credential
and the provider's own CLI or API. Where neither is practical, a control
panel listing pasted by the user is enough. A bare-metal or colocation
provider gets a section too: the machines rented and the address blocks
routed.

## GitHub: what CI creates

With the `gh` CLI and a token in `GH_TOKEN` that can read the organisations'
repositories (including private ones) and their Actions settings:

```
gh api --paginate "orgs/<org>/repos?per_page=100&type=all"
gh api "repos/<org>/<repo>/contents/.github/workflows"
gh api "repos/<org>/<repo>/contents/.github/workflows/<file>" -H "Accept: application/vnd.github.raw"
gh api "repos/<org>/<repo>/actions/variables"
gh api "repos/<org>/<repo>/actions/secrets"            # names and dates only
gh api "repos/<org>/<repo>/actions/workflows/<file>/runs?per_page=1"
```

Download every workflow file and search them locally for provider tokens,
provider CLIs and provisioning tools. Organisation-level variables and
secrets need an admin scope; say so if you could not read them. If the token
has write scopes, tell the user and use it only for reads.

## Domains

### Public registration records

```
curl -sL https://rdap.org/domain/<domain>
```

The JSON has `events` (registration, expiration, last changed), `status`,
the registrar entity and the name servers. The redirector rate-limits after a
handful of queries; then query the registry's own RDAP server, or fall back
to whois on port 43 for endings with no RDAP service.

```
dig +short NS <domain>          # what the registry delegates to
dig +short A <domain>
dig +short MX <domain>
```

### Reading the results

- The registrar of record may be a wholesale platform's parent company, or a
  partner registrar used by a cloud provider. Label the row with where the
  user logs in.
- "Created" in a registrar's export may be the transfer-in date, later than
  the registry's registration date.
- Status `auto renew period` means the registry extended the domain at
  expiry. It does not say whether the owner paid or is letting it lapse.
- A registrar's parking address on a domain is that registrar's default for
  unconfigured DNS, not evidence of expiry.
- A zone hosted at a provider that the registry does not delegate to has no
  effect. Flag it as dead.
- A delegation in a parent zone to name servers where no child zone exists is
  a dead delegation. Flag it.
- An "unverified" registrant contact can lead to suspension. Flag it.

### Records pointing at things you do not have

For every address record, check whether the address is in the inventory or in
one of the listed accounts. If not, look up reverse DNS only:

```
dig +short -x <address>
```

A reverse name belonging to someone else means the address was reassigned and
the record now sends visitors to a stranger. Raise these as open items. Do
not connect to the address.

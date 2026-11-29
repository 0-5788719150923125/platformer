# Fragments

Reusable pieces of configuration, loaded by name and merged in order (`fragments` in `terraform.tfvars`, or `top.yaml` in CI). Inspired by Salt's states and top file, but not called states, so they aren't confused with Terraform's state.

## Structure

Each YAML file may contain:
- `matrix`: CI/CD matrix configuration (for GitHub Actions parallel deployments)
  - `regions`: Array of AWS regions to deploy to
  - Note: Accounts are auto-discovered via AWS Organizations API
- `services`: Service configurations

## Usage

Reference by name in `top.yaml`:

```yaml
targets:
  # Simple pattern matching
  '*-platform-dev':
    - regions-east
    - configuration-management

  # Compound matching with OR (matches either pattern)
  '*uat* or org-staging-*':
    - regions-east
    - configuration-management-monthly

  # Compound matching with AND (matches both patterns)
  '*dev* and *platform*':
    - regions-most
    - configuration-management-hourly
```

**Supported Pattern Types:**
- Simple glob patterns: `'*dev*'`, `'prefix-*'`, `'*-suffix'`
- OR operators: `'pattern1 or pattern2'` - matches either
- AND operators: `'pattern1 and pattern2'` - matches both
- All matching is case-insensitive

## Merging

Fragments apply left-to-right:
- **matrix.regions**: Concatenate and deduplicate arrays
- **services**: Deep merge objects (later overrides earlier)

Example override:
```yaml
# top.yaml
targets:
  'prod-account':
    - configuration-management          # defaults
    - configuration-management-hourly   # overrides to hourly rotation
```

## Storing Fragments Outside This Repo

Fragments don't have to live in `fragments/`. Set `fragment_paths` in `terraform.tfvars` (or a workspace's `terraform.tfvars.<workspace>`) to a list of extra directories to search:

```hcl
fragments = ["my-arcbot", "regions-east"]
fragment_paths = [
  "~/configs/platformer",      # "~" expands to your home directory
  "/srv/platformer/fragments", # absolute paths are used as-is
  "../my-org-fragments",       # relative paths resolve against the repo root
]
```

Search order is your `fragment_paths` entries in the order listed, then `fragments/`, then `tests/fragments/`. Each name in `fragments` loads from the first directory that has `<name>.yaml`, so on a name conflict your copy wins over the repo's. Names still follow the usual rule (lowercase letters, digits, hyphens).

Notes:
- Every listed directory must exist, or plan fails with `Fragment dir(s) not found`. This stops a typo from silently falling through to a same-named fragment in `fragments/`.
- A workspace file's `fragment_paths` replaces the base list rather than adding to it, same as `fragments`. `fragment_paths = []` in a workspace file turns the base list off.
- The archivist bundle includes the fragments you selected from external paths, copied into its `fragments/` (replacing a same-named repo fragment) and scrubbed like everything else. Editing an external fragment rebuilds the archive even without a new commit.
- The portal's fragment catalog lists every fragment in your `fragment_paths` plus `fragments/` (not `tests/fragments/`). External fragments have no GitHub link.
- Tests: `config/tests/fragment_paths.tftest.hcl`, `workspaces/tests/fragment_paths.tftest.hcl`, `archivist/tests/fragments.tftest.hcl`, `tests/fragment_paths.tftest.hcl`.

## Creating Fragments

1. Create `fragments/my-fragment.yaml`
2. Add regions/services configuration
3. Reference in `top.yaml`
4. Test with `scripts/generate-matrix.sh`

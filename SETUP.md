# Homebrew Tap Setup Guide

This guide explains how to set up and maintain the `vyasraos/homebrew-tap` repository for automated POPS CLI distribution.

## Repository Setup

### 1. Initial Repository Structure

The repository is already set up with the following structure:

```
homebrew-tap/
├── Formula/
│   └── pops.rb                    # Main Homebrew formula
├── .github/
│   └── workflows/
│       └── tests.yml              # Formula testing workflow
├── .gitignore                     # Homebrew-specific ignores
├── README.md                      # User documentation
└── SETUP.md                       # This setup guide
```

### 2. GitHub Repository Settings

**Repository Settings to Configure:**

1. **General Settings:**
   - Description: "Homebrew tap for vyasraos projects"
   - Topics: `homebrew`, `tap`, `cli`, `pops`, `jira`
   - Allow merge commits: ✅
   - Allow squash merging: ✅
   - Allow rebase merging: ✅

2. **Branch Protection:**
   - Protect `main` branch
   - Require status checks to pass before merging
   - Require branches to be up to date before merging
   - Include administrators in restrictions: ❌ (needed for auto-updates)

3. **Actions Settings:**
   - Allow GitHub Actions: ✅
   - Allow actions created by GitHub: ✅
   - Allow Marketplace actions by verified creators: ✅

## GitHub Secrets Configuration

### Required Secrets in Main Repository (`vyasraos/pops`)

The main POPS repository needs the following secret for automated Homebrew updates:

#### 1. `HOMEBREW_TAP_TOKEN`

**Purpose:** Allows the release workflow to automatically update the Homebrew formula when new versions are released.

**How to Create:**

1. **Generate Personal Access Token:**
   ```bash
   # Go to GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
   # Or visit: https://github.com/settings/tokens
   ```

2. **Token Configuration:**
   - **Name:** `POPS CLI Homebrew Tap Updates`
   - **Expiration:** 1 year (or custom)
   - **Scopes Required:**
     - ✅ `repo` (Full control of private repositories)
       - This includes: `repo:status`, `repo_deployment`, `public_repo`, `repo:invite`, `security_events`
     - ✅ `write:packages` (if using GitHub Packages)
     - ✅ `workflow` (Update GitHub Action workflows)

3. **Add to Repository Secrets:**
   ```bash
   # Go to: https://github.com/vyasraos/pops/settings/secrets/actions
   # Click "New repository secret"
   # Name: HOMEBREW_TAP_TOKEN
   # Value: [paste your token here]
   ```

#### 2. Additional Secrets (Already Configured)

These should already be set up from the earlier CI/CD setup:

- `NPM_TOKEN`: For npm package publishing
- `SONAR_TOKEN`: For code quality analysis (optional)

### Token Permissions Verification

**To verify the token has correct permissions:**

```bash
# Test token access (replace TOKEN with your actual token)
curl -H "Authorization: token TOKEN" https://api.github.com/repos/vyasraos/homebrew-tap

# Should return repository information, not a 404 or permission error
```

## Automated Update Process

### How the Integration Works

1. **Trigger:** New version tag pushed to `vyasraos/pops` (e.g., `v1.2.3`)

2. **Release Workflow Steps:**
   ```yaml
   # In vyasraos/pops/.github/workflows/release.yml
   update-homebrew:
     name: Update Homebrew Formula
     runs-on: ubuntu-latest
     needs: [validate-release, create-release]

     steps:
     - name: Update Homebrew formula
       uses: mislav/bump-homebrew-formula-action@v3
       with:
         formula-name: pops
         formula-path: Formula/pops.rb
         homebrew-tap: vyasraos/homebrew-tap
         download-url: https://github.com/vyasraos/pops/releases/download/${{ needs.validate-release.outputs.version }}/pops-macos
         commit-message: |
           pops ${{ needs.validate-release.outputs.version }}
       env:
         COMMITTER_TOKEN: ${{ secrets.HOMEBREW_TAP_TOKEN }}
   ```

3. **Automatic Updates:**
   - Formula version updated
   - Download URLs updated to point to new release
   - SHA256 checksums calculated and updated
   - Commit created and pushed to tap repository

### What Gets Updated Automatically

**Formula Changes:**
```ruby
# Before (example)
version "1.0.0"
url "https://github.com/vyasraos/pops/releases/download/v1.0.0/pops-macos"
sha256 "abc123..."

# After (automatic update)
version "1.2.3"
url "https://github.com/vyasraos/pops/releases/download/v1.2.3/pops-macos"
sha256 "def456..."
```

## Manual Maintenance

### Testing Formula Changes

**Before pushing changes to the formula:**

```bash
# Clone the tap repository
git clone https://github.com/vyasraos/homebrew-tap.git
cd homebrew-tap

# Test formula syntax
brew ruby -e "require './Formula/pops.rb'"

# Test formula audit
brew audit --strict Formula/pops.rb

# Test installation (if binary exists)
brew install --formula Formula/pops.rb
brew test pops
brew uninstall pops
```

### Manual Formula Updates

**If automatic updates fail, manual process:**

1. **Update Version:**
   ```ruby
   # In Formula/pops.rb
   version "1.2.3"  # Update this
   ```

2. **Update URLs:**
   ```ruby
   # URLs should use version interpolation
   url "https://github.com/vyasraos/pops/releases/download/v#{version}/pops-macos"
   ```

3. **Update SHA256:**
   ```bash
   # Download the binary and calculate checksum
   curl -L "https://github.com/vyasraos/pops/releases/download/v1.2.3/pops-macos" -o pops-macos
   shasum -a 256 pops-macos

   # Update in formula
   sha256 "new_checksum_here"
   ```

4. **Test and Commit:**
   ```bash
   brew install --formula Formula/pops.rb
   brew test pops

   git add Formula/pops.rb
   git commit -m "pops 1.2.3"
   git push origin main
   ```

## Troubleshooting

### Common Issues

#### 1. **Token Permission Errors**

**Error:** `HTTP 403: Resource not accessible by integration`

**Solution:**
- Verify token has `repo` scope
- Check token hasn't expired
- Ensure token has access to `vyasraos/homebrew-tap`

#### 2. **Formula Update Failures**

**Error:** Automatic update workflow fails

**Debug Steps:**
```bash
# Check workflow logs in vyasraos/pops/.github/workflows/release.yml
# Look for the "Update Homebrew Formula" step

# Common issues:
# - Binary doesn't exist at expected URL
# - SHA256 calculation fails
# - Git conflicts in tap repository
```

#### 3. **Formula Installation Fails**

**Error:** `brew install vyasraos/tap/pops` fails

**Debug Steps:**
```bash
# Check if tap is added
brew tap

# Add tap if missing
brew tap vyasraos/tap

# Check formula syntax
brew audit vyasraos/tap/pops

# Try verbose installation
brew install --verbose vyasraos/tap/pops
```

#### 4. **SHA256 Mismatch**

**Error:** Downloaded file doesn't match expected checksum

**Solution:**
```bash
# Recalculate checksum
curl -L "URL_TO_BINARY" | shasum -a 256

# Update formula with correct checksum
```

### Getting Help

**For Tap-Specific Issues:**
- Create issue in: https://github.com/vyasraos/homebrew-tap/issues

**For Main Project Issues:**
- Create issue in: https://github.com/vyasraos/pops/issues

**For Homebrew General Issues:**
- Homebrew Documentation: https://docs.brew.sh/
- Homebrew Troubleshooting: https://docs.brew.sh/Troubleshooting

## Security Considerations

### Token Security
- Use tokens with minimal required permissions
- Regularly rotate tokens (annually)
- Monitor token usage in GitHub audit log
- Revoke tokens if compromised

### Formula Security
- Verify all URLs point to official releases
- Use HTTPS URLs only
- Verify SHA256 checksums match official releases
- Review automated changes before they're merged

### Repository Security
- Enable branch protection on `main`
- Require status checks for PRs
- Review all manual changes
- Monitor for unauthorized commits

## Maintenance Schedule

### Weekly
- [ ] Monitor automated updates
- [ ] Check GitHub Actions status
- [ ] Review any failed workflows

### Monthly
- [ ] Update repository documentation
- [ ] Review security settings
- [ ] Check token expiration dates

### Quarterly
- [ ] Review and update this setup guide
- [ ] Audit repository permissions
- [ ] Update GitHub Actions if needed

---

**Last Updated:** [Current Date]
**Maintainer:** vyasraos
**Repository:** https://github.com/vyasraos/homebrew-tap
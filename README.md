# Homebrew Tap for vyasraos

This is the official Homebrew tap for vyasraos projects.

## Installation

### Add the Tap

```bash
brew tap vyasraos/tap
```

### Install POPS CLI

```bash
brew install pops
```

### One-liner Installation

```bash
brew install vyasraos/tap/pops
```

## Available Formulas

### =€ POPS CLI

**Playbook Operations CLI** - A powerful tool for Jira management and project automation.

```bash
# Install
brew install vyasraos/tap/pops

# Verify installation
pops --version

# Get help
pops --help
```

**Features:**
- ( Sync Jira Issues: Automatically fetch epics and stories from Jira
- =Ý Create Issues: Build new Jira issues with guided prompts
- = Manage Workflows: Move issues through planning stages
-  Validate Content: Ensure issues meet project standards
- =Á Organize Projects: Maintain clean directory structures

## Getting Started

After installing POPS CLI:

1. **Set up your Jira token:**
   ```bash
   export JIRA_PERSONAL_TOKEN=your_token_here
   ```

2. **Create configuration:**
   ```bash
   # Navigate to your project directory
   cd your-project

   # Create pops.toml configuration
   cat > pops.toml << 'EOF'
   [jira]
   base_url = "https://your-company.atlassian.net"
   project = "PROJ"
   create_directories = true

   [jira.paths]
   master = "planning/master/master.yaml"
   increments = "planning/increments"
   templates = "templates/planning"
   target = "FY26Q1"
   EOF
   ```

3. **Validate setup:**
   ```bash
   pops validate
   ```

4. **Start working with issues:**
   ```bash
   pops fetch-issues      # Sync from Jira
   pops create-issue      # Create new issue
   pops validate-issue    # Check your work
   ```

## Alternative Installation Methods

If you prefer not to use Homebrew:

### Direct Binary Download
```bash
# macOS & Linux one-liner
curl -fsSL https://github.com/vyasraos/pops/releases/latest/download/install.sh | sh

# Manual downloads available at:
# https://github.com/vyasraos/pops/releases/latest
```

### npm Package
```bash
npm install -g pops
```

## Updating

### Update the Tap
```bash
brew update
```

### Update POPS CLI
```bash
brew upgrade pops
```

### Check for Updates
```bash
brew outdated
```

## Troubleshooting

### Formula Issues

**Problem: Formula not found**
```bash
# Solution: Make sure the tap is added
brew tap vyasraos/tap

# Or install directly
brew install vyasraos/tap/pops
```

**Problem: Installation fails**
```bash
# Solution: Update Homebrew and try again
brew update
brew doctor
brew install pops
```

**Problem: Version conflicts**
```bash
# Solution: Uninstall and reinstall
brew uninstall pops
brew install vyasraos/tap/pops
```

### POPS CLI Issues

**Problem: Command not found after installation**
```bash
# Solution: Check installation and PATH
which pops
pops --version

# If not found, try:
brew link pops
```

**Problem: Permission errors**
```bash
# Solution: Check file permissions
ls -la $(which pops)

# Should show executable permissions (-rwxr-xr-x)
```

**Problem: Configuration errors**
```bash
# Solution: Validate configuration
pops validate

# Check configuration file syntax
cat pops.toml
```

## Development

### Testing the Formula Locally

```bash
# Clone this repository
git clone https://github.com/vyasraos/homebrew-tap.git
cd homebrew-tap

# Test the formula
brew install --build-from-source --verbose --debug Formula/pops.rb

# Run formula tests
brew test pops

# Clean up
brew uninstall pops
```

### Contributing

1. Fork this repository
2. Create a feature branch
3. Make your changes
4. Test the formula locally
5. Submit a pull request

**Note:** The formula is automatically updated when new releases are published to the main repository. Manual updates are usually not necessary.

## Automatic Updates

This tap is automatically maintained by GitHub Actions. When a new version of POPS CLI is released:

1. The formula is automatically updated with the new version
2. Download URLs are updated to point to the latest binaries
3. SHA256 checksums are calculated and updated
4. Changes are committed and pushed automatically

## Support

### Documentation
- **Main Documentation**: https://github.com/vyasraos/pops/blob/main/README.md
- **API Documentation**: https://vyasraos.github.io/pops
- **Contributing Guide**: https://github.com/vyasraos/pops/blob/main/CONTRIBUTING.md

### Get Help
- **Issues**: https://github.com/vyasraos/pops/issues
- **Discussions**: https://github.com/vyasraos/pops/discussions
- **Security**: https://github.com/vyasraos/pops/security/policy

### Report Tap Issues
If you encounter issues specific to this Homebrew tap (not the software itself):
- Create an issue in this repository: https://github.com/vyasraos/homebrew-tap/issues

---

## License

This tap repository is licensed under the Apache-2.0 License.
Individual formulas may have their own licenses - see the formula files for details.

**POPS CLI** is licensed under the Apache-2.0 License.
See: https://github.com/vyasraos/pops/blob/main/LICENSE
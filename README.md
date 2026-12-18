# Homebrew Tap for Amber CLI

This is a [Homebrew](https://brew.sh) tap for the [Amber CLI](https://github.com/amberframework/amber_cli) - a command-line tool for managing Crystal web applications built with the Amber Framework.


## Installation

```bash
# Add the tap
brew tap amberframework/homebrew-amber-cli

# Install amber-cli
brew install amber-cli
```

Or install directly:

```bash
brew install amberframework/homebrew-amber-cli/amber-cli
```

## This Is Currently Experimental!

This is currently testing what it would be like to provide a precompiled binary to make getting started as fast as possible. This does mean we may have mistakes in the configuration for new users. If you run into weird issues, try re-installing from source with `brew install --from-source amber-cli` to have a fresh copy compiled. You'll most likely see more meaningful errors that can be installed by additional `brew install` commands for any missing packages. Please open an issue and report these so I can update the Formula for future fans!

## Usage

After installation, you can use the `amber` command:

```bash
# Check version - prints general help info
amber

# Get help
amber --help

# Create a new Amber application
amber new my_app

# Generate components
amber generate controller users
amber generate model post
```

## Updating

```bash
# Update the tap
brew update

# Upgrade amber-cli
brew upgrade amber-cli
```

## About

- **Homepage**: https://amberframework.org
- **Source Code**: https://github.com/homebrew-amber-cli/amber_cli
- **Issues**: Please report issues to the [main repository](https://github.com/amberframework/amber_cli/issues)

## Formula

The formula is located at `Formula/amber-cli.rb` and supports:

- macOS on Apple Silicon (Intel Macs are not supported)
- Linux (x86_64)

## Contributing

1. Fork this repository
2. Make your changes to the formula
3. Test locally: `brew install --build-from-source ./Formula/amber-cli.rb`
4. Submit a pull request
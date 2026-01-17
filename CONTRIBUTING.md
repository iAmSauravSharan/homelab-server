# Contributing to Homelab Server

First off, thank you for considering contributing to Homelab Server! 🎉

This project aims to make self-hosting accessible, secure, and easy for everyone. Whether you're fixing a bug, adding a feature, or improving documentation, your contribution is valuable.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Style Guidelines](#style-guidelines)
- [Community](#community)

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code. Please report unacceptable behavior by opening an issue.

## Getting Started

### Prerequisites

- Windows 10/11 with WSL2
- Docker Desktop
- Git
- Basic understanding of Docker, reverse proxies, and networking

### Quick Development Setup

```powershell
# Fork and clone the repository
git clone https://github.com/YOUR_USERNAME/homelab-server.git
cd homelab-server

# Run setup (installs dependencies)
.\scripts\setup.ps1

# Create your .env from template
copy .env.example .env

# Start the stack
.\scripts\start.ps1
```

## How Can I Contribute?

### 🐛 Reporting Bugs

Before creating bug reports, please check existing issues to avoid duplicates.

**Great bug reports include:**
- Clear, descriptive title
- Steps to reproduce the issue
- Expected vs actual behavior
- Your environment (Windows version, Docker version, etc.)
- Relevant logs (`docker compose logs <service>`)

### 💡 Suggesting Features

We love new ideas! When suggesting features:

- Check if it's already been suggested
- Explain the use case and why it would be valuable
- Consider if it fits the project's goal (simple, secure, self-hosted)

### 🔧 Adding New Services

Want to add a new service? Great! Here's how:

1. **Check if it's been requested** - Look through issues
2. **Create an issue first** - Discuss before implementing
3. **Follow the existing pattern** - Look at how other services are configured
4. **Include documentation** - Update README with the new service
5. **Test thoroughly** - Ensure it works with the existing stack

**Service Requirements:**
- Must work with Traefik reverse proxy
- Must support Authelia authentication (or have good reason not to)
- Should follow security best practices
- Should be actively maintained upstream

### 📝 Improving Documentation

Documentation improvements are always welcome:

- Fix typos or unclear instructions
- Add examples or screenshots
- Translate to other languages
- Add troubleshooting tips

### 🔒 Security Improvements

Found a security issue? 

- **DO NOT** open a public issue
- Email the maintainers directly or use GitHub's security advisories
- We take security seriously and will respond promptly

## Development Setup

### Project Structure

```
homelab-server/
├── config/              # Service configurations
│   ├── authelia/        # 2FA gateway
│   ├── homepage/        # Dashboard
│   ├── traefik/         # Reverse proxy
│   └── ...
├── scripts/             # PowerShell automation
├── docker-compose.yml   # Main compose file
└── .env.example         # Environment template
```

### Adding a New Service

1. Add the service to `docker-compose.yml`:

```yaml
  your-service:
    image: your/image:latest
    container_name: your-service
    restart: unless-stopped
    security_opt:
      - no-new-privileges:true
    networks:
      - traefik-public
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.yourservice.rule=Host(`yourservice.${SUBDOMAIN}.${DOMAIN}`)"
      - "traefik.http.routers.yourservice.entrypoints=websecure"
      - "traefik.http.routers.yourservice.tls=true"
      - "traefik.http.routers.yourservice.middlewares=authelia@docker"
      - "traefik.http.services.yourservice.loadbalancer.server.port=8080"
```

2. Add configuration files to `config/your-service/`
3. Update `config/homepage/services.yaml`
4. Update README.md
5. Test the integration

### Testing Your Changes

```powershell
# Stop existing stack
.\scripts\stop.ps1

# Start with your changes
.\scripts\start.ps1

# Check logs for errors
docker compose logs -f

# Verify all services are healthy
docker compose ps
```

## Pull Request Process

1. **Fork** the repository
2. **Create a branch** from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Make your changes** following our style guidelines
4. **Test thoroughly** - ensure nothing is broken
5. **Commit** with clear, descriptive messages:
   ```bash
   git commit -m "feat: add vaultwarden password manager service"
   ```
6. **Push** to your fork:
   ```bash
   git push origin feature/your-feature-name
   ```
7. **Open a Pull Request** with:
   - Clear description of changes
   - Screenshots if applicable
   - Link to related issue(s)

### Commit Message Format

We follow [Conventional Commits](https://www.conventionalcommits.org/):

```
type(scope): description

[optional body]
[optional footer]
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `style`: Formatting, no code change
- `refactor`: Code restructuring
- `test`: Adding tests
- `chore`: Maintenance tasks

Examples:
```
feat(services): add vaultwarden password manager
fix(traefik): correct SSL configuration for websockets
docs(readme): add troubleshooting section for Redis
```

## Style Guidelines

### Docker Compose

- Use explicit image tags when possible (avoid `latest` in production examples)
- Always include `restart: unless-stopped`
- Always include `security_opt: - no-new-privileges:true`
- Group related services with comments
- Use environment variables for configuration

### PowerShell Scripts

- Use proper error handling (`$ErrorActionPreference = "Stop"`)
- Include helpful comments
- Use consistent naming (PascalCase for functions)
- Provide user feedback with colored output

### YAML Configuration

- Use 2-space indentation
- Include comments explaining non-obvious settings
- Group related settings together

### Documentation

- Use clear, simple language
- Include examples
- Add tables for complex information
- Use emoji sparingly for visual hierarchy

## Community

### Getting Help

- 📖 Check the [README](README.md) first
- 🔍 Search existing [issues](../../issues)
- 💬 Open a new issue for questions
- 🌟 Star the repo if you find it useful!

### Recognition

Contributors are recognized in:
- The GitHub contributors page
- Release notes for significant contributions

---

Thank you for contributing to Homelab Server! Together, we're making self-hosting accessible to everyone. 🏠✨

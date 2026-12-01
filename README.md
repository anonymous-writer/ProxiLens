# ProxiLens

**Duo Push authentication for Linux desktop sessions and administrative
actions.**

ProxiLens is a Linux desktop application that integrates Duo Security
authentication with the GNOME desktop and system authentication. It
provides a central place to configure Duo, manage authentication
integrations, and control the ProxiLens GNOME components.

```{=html}
<p align="center">
```
<p align="center">
  <img
    src="https://raw.githubusercontent.com/anonymous-writer/ProxiLens/main/docs/ProxiLens-Projekt.png"
    alt="ProxiLens project overview"
    width="72%">
</p>

## Screenshots

<p align="center">
  <img
    src="https://raw.githubusercontent.com/anonymous-writer/ProxiLens/main/docs/screenshot1.png"
    alt="ProxiLens desktop application"
    width="100%">
</p>

<p align="center">
  <img
    src="https://raw.githubusercontent.com/anonymous-writer/ProxiLens/main/docs/AppleWatch.png"
    alt="ProxiLens Apple Watch screenshot"
    width="30%">
  &nbsp;
  <img
    src="https://raw.githubusercontent.com/anonymous-writer/ProxiLens/main/docs/iPhone.png"
    alt="ProxiLens iPhone screenshot"
    width="30%">
</p>

<p align="center">
  <em>ProxiLens desktop application, Apple Watch and iPhone views</em>
</p>

## Features

### Duo authentication

-   Connects directly to the Duo Auth API.
-   Tests the Duo API connection and sends test Push requests.
-   Uses Duo Push as the primary authentication method for supported
    integrations.
-   Provides an explicit Ubuntu password option where the system
    authentication prompt supports it. Password fallback is a deliberate
    user choice; a Duo failure does not silently switch to a password.
-   Stores Duo configuration in the user's encrypted GNOME Keyring and
    securely transfers the system-service configuration when system
    authentication is configured.

### System authentication

ProxiLens can integrate Duo authentication with:

-   **sudo (PAM):** Protects supported `sudo` authentication requests
    with Duo Push.
-   **Polkit (PAM):** Adds Duo Push authentication to supported Polkit
    authorization prompts for administrative desktop actions.

A background **ProxiLens Policy Service** brokers authentication
requests from the PAM module and communicates with Duo. The service runs
with system privileges and is installed and managed separately from the
desktop application.

The sudo and Polkit integrations have separate installation and removal
controls in the ProxiLens application. Installing or removing either
integration requires administrator privileges.

### GNOME desktop integration

ProxiLens provides two independently managed GNOME Shell extensions:

-   **GNOME lock-screen -- Duo unlock (`proxilens-input@local`):** Adds
    ProxiLens Duo functionality to the GNOME lock screen.
-   **GNOME Polkit -- Duo auto-selection
    (`proxilens-polkit-hotkey@local`):** Supports the ProxiLens Duo
    selection flow in Polkit authentication prompts.

The extensions are managed separately in the application. On Wayland,
logging out and back in may be required after installing, removing, or
changing an extension.

### Wake agent and power management

The optional ProxiLens Wake Agent runs independently of the settings
window. It supports the desktop's configured wake/resume workflow after
standby or sleep.

### Desktop application

-   Fyne desktop interface.
-   German, English, and Spanish interface translations.
-   System status view for the GNOME session, Duo configuration, PAM
    integrations, and policy service.
-   Separate controls for installing and removing sudo, Polkit, GNOME
    extensions, and the Wake Agent.
-   Encrypted storage for Duo credentials using the GNOME Keyring.

## Installation

Download the Debian package for your system architecture from the
project's GitHub Releases page and install it using your package
manager.

For example:

``` sh
sudo apt install ./ProxiLens_VERSION_linux-amd64.deb
```

Replace the filename with the package you downloaded.

After installation:

1.  Start **ProxiLens** from the applications menu.
2.  Enter your Duo Integration Key, Secret Key, API hostname, and Duo
    username.
3.  Save the configuration and use **Check connection** to verify
    connectivity with Duo.
4.  Use the **System authentication** controls to install the sudo
    and/or Polkit integration if you want to protect those
    authentication paths.
5.  Install or enable the GNOME extensions you want to use from **GNOME
    extensions & power management**.
6.  If GNOME requests it, log out and back in for extension changes to
    take effect.

The exact integrations available depend on the Linux distribution, GNOME
version, and installed system components.

## Requirements

-   Linux with systemd.
-   GNOME desktop for GNOME Shell extensions and lock-screen
    integration.
-   GNOME Keyring for encrypted credential storage.
-   Linux-PAM and Polkit for the corresponding system-authentication
    integrations.
-   A Duo account and Duo Auth API application with its Integration Key,
    Secret Key, API hostname, and username.
-   Administrator privileges to install or remove system-level
    components.

The GNOME extensions are intended for compatible GNOME Shell versions.
Check the release notes and package contents for the supported GNOME
versions.

## Security notes

-   The Duo Secret Key is sensitive and must never be shared in
    screenshots, logs, issue reports, or support requests.
-   Duo credentials are stored encrypted using the GNOME Keyring. The
    system service uses a separately managed root-owned configuration
    for PAM authentication.
-   The policy service validates local authentication requests before
    asking Duo to authenticate them.
-   Duo Push is the primary method. A password is used only when the
    user explicitly selects the password option in a supported prompt.
-   A failed or denied Duo request does not automatically grant access
    or trigger an automatic password fallback.
-   Installing PAM modules, changing PAM configuration, and enabling
    system services affect system authentication. Keep a working
    administrator session available when changing these settings.
-   Before changing authentication configuration on a production
    machine, ensure that you understand the recovery procedure for your
    distribution.

## Build from source

Install the Go toolchain and the development dependencies required by
the Fyne GUI and Linux-PAM module.

Run the project's tests:

``` sh
go test ./...
```

Build the desktop application:

``` sh
go build -trimpath -o proxilens-ui .
```

The Debian package is built using the packaging files in `debian/` and
the project's CI workflow. Use the repository's documented build
workflow to produce packages for the supported architectures.

## Project components

The repository contains the desktop application, Duo API client,
privileged policy service, PAM integration, GNOME Shell extensions, Wake
Agent, installation scripts, and Debian packaging.

-   `cmd/` --- service and helper program entry points.
-   `internal/` --- application, configuration, authentication, and
    system-integration code.
-   `pam/` --- ProxiLens PAM module and build support.
-   `gnome-extension/` --- GNOME Shell extensions.
-   `scripts/` --- installation, removal, and configuration scripts.
-   `debian/` --- Debian package metadata and installation rules.

## Support and contributions

Please report reproducible bugs and feature requests through the
project's GitHub Issues page. Include the Linux distribution, GNOME
Shell version, package version, and relevant error messages. **Never
include Duo Secret Keys, passwords, or other credentials** in an issue
report.

## License

See the `LICENSE` file in this repository.

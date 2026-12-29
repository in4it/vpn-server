# Release Notes

## Version v1.1.27
* Security: SAML library updates (gosaml2 v0.13.0, goxmldsig v1.6.2). On servers with a SAML provider configured, a request without a valid signature could cause excessive CPU and memory use (GHSA-2wj8-hm29-c84x, GHSA-vwxh-3gcr-r2xc, GHSA-88g8-7jmx-2v98, GHSA-g782-5f5f-vhqf, GHSA-xwwq-pphp-q897), and a captured encrypted assertion could be decrypted (CVE-2026-152870)
* Security: a rejected SAML login returns a generic error. The reason is in the server log
* SAML: if your identity provider encrypts assertions, it must sign the whole response or use AES-GCM. Assertions encrypted with AES-CBC in an unsigned response, or with RSA PKCS#1 v1.5 key transport, are rejected
* SAML: assertions without an audience restriction are rejected
* Security: images rebuilt with the latest Ubuntu security updates
* Dependency updates (go-devops-platform v0.1.22)

## Version v1.1.26
* Security: Go 1.26.12, which fixes excessive CPU and memory use in HTTP request and form parsing (net/http, mime/multipart: GO-2026-7037, GO-2026-7039, GO-2026-7051, GO-2026-7052) and HTTP/2 connection pooling through HTTPS proxies (GO-2026-7049)
* Security: golang.org/x/net v0.65.0 (GO-2026-7051, GO-2026-7052)
* Security: images rebuilt with the latest Ubuntu security updates
* Dependency updates (golang.org/x/crypto v0.62.0 and other golang.org/x packages, go-devops-platform v0.1.21 with AWS SDK updates, npm packages)

## Version v1.1.25
* Security: images rebuilt with the latest Ubuntu security updates
* Security: cross-spawn 7.1.2 in the webapp build tooling (GHSA-ghv9-86vm-4v8m)
* Dependency updates (golang-jwt v5.4.0, gopacket v1.8.1, go-devops-platform v0.1.20 with AWS SDK updates, npm packages)

## Version v1.1.24
* Security: Go 1.26.11, which fixes an HTTP server crash (net/http, GO-2026-6859)
* Security: images rebuilt with the Ubuntu kernel security update for CVE-2026-98432
* Security: golang.org/x/crypto v0.59.0, which removes the unmaintained openpgp package (GO-2026-5932)
* Dependency updates (go-jose v4.1.9, gopacket v1.7.7, golang.org/x/net v0.63.0 and other golang.org/x packages, npm packages)

## Version v1.1.23
* Security: rebuilt images with the latest Ubuntu security updates, including brotli (USN-8956-1, CVE-2026-111497)
* Security: golang.org/x/net v0.62.0 (GO-2026-6860, GO-2026-6866) and follow-redirects 1.16.2 (GHSA-mrwp-f3q8-3g9p)
* Dependency updates (go-jose v4.1.7 and npm packages)

## Version v1.1.22
* Security: Go 1.26.10, which fixes a vulnerability in certificate verification (crypto/x509, GO-2026-6809)
* Dependency updates (go-jose v4.1.6, mdlayher/socket v0.8.0)

## Version v1.1.21
* UI: confirmation before deleting users, connections, OIDC/SAML providers and MFA factors, and before regenerating the SCIM token
* UI: error messages for failed actions, and better handling of expired sessions
* UI: changing your own password now requires your current password
* VPN: a user can create up to 25 VPN connections
* VPN: VPN settings and templates are validated before they are saved, and the VPN keeps running when a new configuration can't be applied
* VPN: the server template no longer supports custom `PreUp`/`PostUp`/`PreDown`/`PostDown` commands. See the [FAQ](faq.md#the-server-template-contains-unsupported-settings) if your server template contains custom commands
* Authentication: improvements to OIDC, SAML and MFA (TOTP) logins
* SCIM: paging follows RFC 7644, renaming a user to an existing username returns an error, and the SCIM token keeps working after a restart
* Upgrade: more reliable upgrades and service restarts
* Packet logs: logging resumes automatically after a low disk space event
* `reset-admin-password`: the new password needs to be entered twice and needs to be at least 8 characters
* Dependency updates (Go 1.26.9 and npm packages)

Note: after upgrading, make sure to close any old browser tabs to ensure the new UI version is loaded.

## Version v1.1.5 - v1.1.10
* Maintenance release (dependency updates)

## Version v1.1.4
* Improved setup flow for AWS & DigitalOcean

## Version v1.1.3
* New feature: Log packets traversing the VPN Server. This release supports logging TCP / DNS / HTTP / HTTPS packets and inspecting the destination of HTTP/HTTPS packets.

## Version v1.1.2
* UI: fixes in user creation

## Version v1.1.0
* UI: change VPN configuration within the admin UI
* UI: ability to reload WireGuard® configuration 
* UI: modify client/server WireGuard® configuration files using templates

Note: after upgrading, make sure to close any old browser tabs to ensure the new UI version is loaded.

## Version v1.0.41
* UI: axios version bump
* UI: disable HTTPS forwarding when the request is served over HTTP
* UI: general improvements

## Version v1.0.40
* GCP marketplace release

## Version v1.0.39
* DigitalOcean marketplace release

## Version v1.0.38
* General bug fixes

## Version v1.0.37
* SAML Support for authentication
* SCIM Support for provisioning

## Version v1.0.36
* An administrator will now be alerted when there is a new version of the VPN Server available. An upgrade procedure to the latest version can be started from the admin web UI. 
* Minor bug fixes

Upgrade instructions can be found [here](upgrade.md).

Once upgraded to this release, new upgrades can be done through the UI.

## Version v1.0.35
* Fix an IP address management issue where the same IP address is handed out in some cases

## Version v1.0.34
* Fix config parsing issue in client config for Windows clients

## Version v1.0.33

* Profile page with password change and MFA support (Google Authenticator)

## Version v1.0.32
* Initial release

## Version v1.0.31

* Fixes to get to initial release

## Version v1.0.30

* Local Users Support
* OIDC Support
* WireGuard® for VPN Connections

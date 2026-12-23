# Security

Report problems privately through GitHub's "Report a vulnerability" button on this repository.

## Things to know

- The TV signs its own certificate, so RemoBee cannot verify it. It is accepted only for the
  IP address you entered. Someone who can intercept traffic on your network could pose as the
  TV and read the token.
- The device information request on port 8001 is plain HTTP.
- The token lets its holder control the TV. It is stored in the login keychain.

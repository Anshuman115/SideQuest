import '../concept.dart';

const oauth2Authorization = Concept(
  id: 'oauth2-authorization',
  name: 'OAuth 2.0 authorization',
  summary:
      'Let an app act on your account at another service, with limited access and without your password.',
  how:
      'You are sent to the service, sign in there and approve specific access, such as reading your calendar. The app gets a short code and exchanges it for an access token. A check called PKCE stops a stolen code from being used.',
  avoid:
      'OAuth alone does not tell the app who you are. Use OpenID Connect for sign in. Anyone holding a plain access token can use it.',
);

const jwtTokens = Concept(
  id: 'jwt-tokens',
  name: 'JWT tokens',
  summary:
      'A signed piece of text carrying facts such as a user ID, which a server can check without looking it up.',
  how:
      'A token has a header, the facts and a signature. The server verifies the signature with a key, then checks who it is meant for and when it expires. A 15 minute expiry limits how long a stolen one works.',
  avoid:
      'A normal signed JWT is readable by anyone, so put no secrets in it. Revoking one early needs a server side check.',
);

const encryptionAtRest = Concept(
  id: 'encryption-at-rest',
  name: 'Encryption at rest',
  summary:
      'Stored data is scrambled, so a stolen disk or copied file is unreadable without the key.',
  how:
      'Data is encrypted before it is written and decrypted when an allowed program reads it. A key service holds the keys apart from the data. If someone takes a backup drive but not the key, the patient records stay unreadable.',
  avoid:
      'It does not stop a hacked app or account that is allowed to read the data. It does not protect data on the network. Losing the key loses the data.',
);

const ddosProtection = Concept(
  id: 'ddos-protection',
  name: 'DDoS protection',
  summary:
      'Filter or soak up a flood of hostile traffic before it takes your service down.',
  how:
      'A provider with a large network sits in front of your servers. The same address is announced from many places, so the flood splits among them. Obvious junk is dropped there, and suspicious requests can be limited or challenged.',
  avoid:
      'Limits inside your app cannot help once the network link is full. Hide the origin address, or attackers may go around the protection.',
);

const mtls = Concept(
  id: 'mtls',
  name: 'Mutual TLS (mTLS)',
  summary:
      'Both sides of a connection show certificates, so each one can check who the other is.',
  how:
      "Ordinary TLS usually proves only the server's identity. With mTLS the client also presents a certificate and proves it holds its private key. A billing service can then accept calls from the order service and refuse other machines.",
  avoid:
      'It identifies the caller but does not decide what the caller may do. Certificates expire, so renewal must be automatic and watched.',
);

const webhookSignatures = Concept(
  id: 'webhook-signatures',
  name: 'Webhook signatures',
  summary:
      'A signature sent with each webhook that shows it came from the expected sender and was not changed.',
  how:
      'The sender computes a code from the message body using a shared secret, often HMAC. You compute it again over the raw bytes and compare. A forged "payment received" call without the secret fails. A signed timestamp helps reject old copies.',
  avoid:
      'It does not hide the content or stop duplicates. A real message can arrive twice, so also record event IDs.',
);

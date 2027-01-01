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

const parameterizedQueries = Concept(
  id: 'parameterized-queries',
  name: 'Parameterized queries',
  summary:
      'Send a query with gaps in it, and send the values that fill the gaps separately.',
  how:
      'The query says "find the user whose email is ?". The value ana@example.com is handed over on its own. The library or the database keeps it a value, so it can only be compared, whatever characters it holds.',
  avoid:
      'It protects a query only if every typed value goes into a gap. It does not decide whether this person may see the row.',
);

const passwordHashing = Concept(
  id: 'password-hashing',
  name: 'Password hashing',
  summary:
      'Store a slow one-way code of each password, so a stolen table is expensive to guess.',
  how:
      'At sign-up, a game picks a random value (a salt), runs it with the password through a slow hash such as Argon2id, and stores the result. At login it repeats the work and compares. A thief must repeat it for every guess and every player.',
  avoid:
      'It cannot rescue a password that is among the first guesses. If you need the original back, to pass it on elsewhere, a hash cannot give it to you.',
);

const objectAuthorization = Concept(
  id: 'object-level-authorization',
  name: 'Object-level authorization',
  summary:
      'On every request, check that this person may do this to this particular record.',
  how:
      'A signed-in shopper asks for order 71. The server looks for an order that has number 71 and belongs to that shopper. If there is none, it answers "not found". The same rule guards changing, deleting and exporting.',
  avoid:
      'It is a different question from "is this person signed in?" and from "may this role use this page?". You need those checks too.',
);

const outputEncoding = Concept(
  id: 'output-encoding',
  name: 'Output encoding',
  summary:
      'Rewrite special characters as text goes into a page, so the browser shows them and runs nothing.',
  how:
      'A visitor signs a guest book as "Tom <3 Ana". The page sends a code in place of the <, and the browser draws it as <. Most web frameworks do this by default. The stored name keeps its original characters.',
  avoid:
      'Each place in a page has its own rules, so use an encoder made for that place. Encoding twice shows readers the codes.',
);

const requestForgery = Concept(
  id: 'cross-site-request-forgery',
  name: 'Cross-site request forgery',
  summary:
      'Another website makes a visitor\'s browser send your site a request, and the browser adds the login cookie.',
  how:
      'A blog page posts a hidden form to a shop where the reader is signed in. The shop sees a valid cookie. It can refuse if every real form carries a secret value (a CSRF token) that the blog cannot read.',
  avoid:
      'Checking that the visitor is signed in does not help, because they are. The secret helps only if the server checks it on every change.',
);

const serverSideRequestForgery = Concept(
  id: 'server-side-request-forgery',
  name: 'Server-side request forgery',
  summary:
      'Someone gives your server an address to open, and it leads to a place only your server can reach.',
  how:
      'A chat app fetches a preview for each pasted link. A link that leads to an internal dashboard would put its contents in the chat. The app checks the numeric address it is about to connect to, and refuses any that is not public.',
  avoid:
      'Checking the text of a link is not enough, because names and redirects can lead anywhere. "Not public" covers more than the usual private ranges, so use a library that knows them.',
);

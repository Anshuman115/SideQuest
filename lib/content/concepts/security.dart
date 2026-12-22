import '../concept.dart';

const oauth2Authorization = Concept(
  id: 'oauth2-authorization',
  name: 'OAuth 2.0 authorization',
  category: ConceptCategory.security,
  definition:
      'A framework that lets a user grant a third-party application limited access to their resources on another service, without sharing their password.',
  eli5Definition:
      'Giving a valet a special valet key that can only start the car and open the trunk, not open your glovebox or home garage.',
  technicalDefinition:
      'OAuth 2.0 defines flows (most commonly authorization code with PKCE for public clients) where the user authenticates with the resource owner, grants scoped consent, and the client receives a short-lived access token (and often a refresh token) from the authorization server; the client never sees the actual password, and the scope limits access.',
  whyItExists: [
    'Sharing passwords with third-party apps is a massive security and revocation liability',
    'Scoped tokens limit exactly what a client can access, and for how long',
    'Refresh tokens let access be revoked centrally without users changing their password',
  ],
  examples: [
    'Sign in with Google letting an app get a limited-scope token instead of your Google password',
    'A third-party calendar app requesting read-only access to your Google Calendar via OAuth scopes',
  ],
  whenNotToUse:
      'Do not use OAuth 2.0 alone as proof of user identity. Use OpenID Connect when authentication and identity claims are required.',

  color: 0xFFFFD166,
);

const jwtTokens = Concept(
  id: 'jwt-tokens',
  name: 'JWT tokens',
  category: ConceptCategory.security,
  definition:
      'A compact, self-contained, signed token format used to represent claims like user identity that a server can verify without a database lookup.',
  eli5Definition:
      'A wristband stamped and signed by the venue at the door; security anywhere in the building can check the stamp itself instead of calling the front desk every time.',
  technicalDefinition:
      'A JWT consists of a base64url-encoded header, payload, and a signature (HMAC or RSA/ECDSA) that lets any service holding the shared secret or public key verify authenticity and expiry without a database round trip; a compromised token cannot be revoked before expiry without an extra revocation list, so expiry times are kept short and paired with refresh tokens.',
  whyItExists: [
    'Verifying a signature is far cheaper than a database round trip on every authenticated request',
    'Statelessness lets any service instance verify a token without shared session storage',
    'Self-contained claims avoid an extra lookup to determine permissions',
  ],
  examples: [
    'An API gateway verifying a JWT signature and expiry before routing to a backend',
    'Auth0 and Firebase Auth issuing short-lived JWT access tokens paired with refresh tokens',
  ],
  whenNotToUse:
      "Avoid JWTs for data that must be instantly revocable unless paired with a short expiry and a revocation check; a stateless token can't be un-issued before it expires.",

  color: 0xFFEF6461,
);

const encryptionAtRest = Concept(
  id: 'encryption-at-rest',
  name: 'Encryption at rest',
  category: ConceptCategory.security,
  definition:
      "Encrypting stored data on disk so it's unreadable without the decryption key, protecting against exposure if physical storage or backups are stolen or leaked.",
  eli5Definition:
      'Locking your documents inside a safe, not just a filing cabinet; if someone steals the whole cabinet, they still cannot read what is inside.',
  technicalDefinition:
      'Data is encrypted with a symmetric key (typically AES-256) before being written to disk, with keys managed by a key management service that supports rotation and access auditing; this protects against a stolen disk or leaked backup, but does not by itself protect data being actively processed in memory or in transit.',
  whyItExists: [
    'Physical disks, snapshots, and backups can be lost, stolen, or improperly decommissioned',
    'Regulatory regimes often mandate encryption at rest for sensitive data',
    "Key management separation means a storage breach alone doesn't expose plaintext data",
  ],
  examples: [
    'S3 server-side encryption (SSE-KMS) on stored objects',
    'RDS/Aurora encrypting the underlying storage volume with a KMS-managed key',
  ],
  whenNotToUse:
      'Do not treat encryption at rest as protection from an application or account that already has legitimate decryption access. Authorization and key isolation still matter.',

  color: 0xFF8AC6D1,
);

const ddosProtection = Concept(
  id: 'ddos-protection',
  name: 'DDoS protection',
  category: ConceptCategory.security,
  definition:
      'Techniques that absorb or filter out a flood of malicious or excessive traffic aimed at overwhelming a service, before it reaches the application.',
  eli5Definition:
      "A sturdy sea wall built in front of a town that absorbs the force of a storm surge so the town's own buildings never have to withstand it directly.",
  technicalDefinition:
      'Layered defenses include edge scrubbing absorbing volumetric traffic at the network edge before it reaches origin infrastructure, anycast routing to spread load across many points of presence, rate limiting and challenge pages at L7 to filter bot traffic, and autoscaling combined with circuit breakers so any traffic that gets through does not cascade into a full outage.',
  whyItExists: [
    'Volumetric attacks can generate far more traffic than any single origin can absorb directly',
    'Filtering malicious traffic at the network edge protects origin capacity for legitimate users',
    'Distinguishing bots from real users requires different techniques than blocking raw packet floods',
  ],
  examples: [
    'AWS Shield and Cloudflare absorbing large-scale volumetric DDoS attacks at the edge',
    'A login endpoint adding a CAPTCHA challenge under suspected credential-stuffing traffic',
  ],
  whenNotToUse:
      'Do not rely only on application rate limits for volumetric attacks. Traffic must be absorbed or filtered before it exhausts the application network path.',
  tools: ['AWS WAF', 'Cloudflare DDoS Protection'],
  color: 0xFFB8B8FF,
);

const mtls = Concept(
  id: 'mtls',
  name: 'Mutual TLS (mTLS)',
  category: ConceptCategory.security,
  definition:
      'A TLS handshake variant where both the client and the server present certificates, so each side cryptographically verifies the identity of the other.',
  eli5Definition:
      "Regular TLS is like checking the ID of the shop you're buying from; mTLS is like the shop also checking your ID before letting you in.",
  technicalDefinition:
      "Standard TLS only authenticates the server to the client; mTLS adds a client certificate exchange so the server also verifies the client against a trusted certificate authority, commonly used for service-to-service authentication inside a mesh where every workload gets a short-lived identity certificate. Certificate rotation is the operational hazard: certificates typically expire on the order of hours to days in a mesh like Istio, and if the rotation pipeline (often backed by SPIFFE/SPIRE or a mesh's own CA) fails silently, expiring certs cause a cascading wave of connection failures right at expiry.",
  whyItExists: [
    'Zero-trust network architectures assume the network itself is not trusted, so every service must prove its identity on every connection',
    'Prevents a compromised or rogue workload from impersonating a legitimate service caller',
    "Removes reliance on network-location-based trust (e.g. 'anything inside the VPC is trusted')",
  ],
  examples: [
    'Istio automatically issuing and rotating short-lived mTLS certificates for every pod via its built-in CA',
    'SPIFFE/SPIRE providing workload identity certificates for mTLS across a multi-cluster fleet',
  ],
  whenNotToUse:
      'Do not adopt mutual TLS without automated certificate issuance, rotation, revocation, and observability. Manual certificate operations will become an outage source.',
  tools: ['AWS Private CA', 'cert-manager'],
  color: 0xFF69E3C5,
);

import '../concept.dart';

const dnsResolution = Concept(
  id: 'dns-resolution',
  name: 'DNS resolution',
  category: ConceptCategory.networking,
  definition:
      'Translating a human-readable domain name into the IP address a client needs to open a connection.',
  eli5Definition:
      "Like calling directory assistance to get someone's phone number before you can actually call them.",
  technicalDefinition:
      "A DNS resolver walks the hierarchy from root servers to TLD servers to authoritative nameservers, caching results according to each record's TTL; techniques like GeoDNS or latency-based routing return different IPs per requester location, and DNS is also used for service discovery and load balancing at the edge.",
  whyItExists: [
    'IP addresses are hard for humans to remember and can change without changing the domain',
    'Caching with TTLs distributes lookup load and speeds up repeat connections',
    'GeoDNS lets a single domain route users to their nearest regional deployment',
  ],
  examples: [
    'Route 53 latency-based routing sending EU users to the eu-west-1 endpoint',
    "A CDN's authoritative DNS returning the nearest edge POP's IP",
  ],
  whenNotToUse:
      'Do not rely on very short DNS TTLs as an instant failover mechanism. Resolvers and clients may cache longer, so critical failover needs additional controls.',

  color: 0xFFB8B8FF,
);

const tcpVsUdp = Concept(
  id: 'tcp-vs-udp',
  name: 'TCP vs UDP',
  category: ConceptCategory.networking,
  definition:
      "TCP is a connection-oriented, reliable, ordered transport protocol; UDP is connectionless, unordered, and doesn't guarantee delivery.",
  eli5Definition:
      'TCP is a phone call where you confirm each sentence was heard; UDP is shouting information across a room without waiting to see if anyone caught it.',
  technicalDefinition:
      'TCP establishes a connection via a three-way handshake, guarantees ordered delivery via sequence numbers, and retransmits lost segments, at the cost of head-of-line blocking and handshake/congestion-control latency. UDP sends independent datagrams with no delivery or ordering guarantee, trading reliability for lower latency.',
  whyItExists: [
    'Some applications need guaranteed, ordered delivery',
    'Others need minimum latency and can tolerate loss, like live video or gaming',
    'Retransmission and ordering guarantees inherently add latency TCP-based apps must accept',
  ],
  examples: [
    'HTTP/1.1 and HTTP/2 running over TCP for reliable page loads',
    'WebRTC and DNS queries using UDP for low-latency, loss-tolerant traffic',
  ],
  whenNotToUse:
      'Do not choose UDP merely because it is faster. If the application needs ordering, retransmission, or congestion control, those responsibilities still have to exist somewhere.',

  color: 0xFFC6F66A,
);

const tlsHandshake = Concept(
  id: 'tls-handshake',
  name: 'TLS handshake',
  category: ConceptCategory.networking,
  definition:
      'The process by which a client and server negotiate encryption keys and verify identity before exchanging encrypted application data.',
  eli5Definition:
      "Two spies agreeing on a secret code and confirming each other's identity badge before whispering anything sensitive.",
  technicalDefinition:
      'In TLS 1.3, the client and server exchange key-share parameters and negotiated ciphers in a single round trip, the server presents a certificate signed by a trusted CA for authentication, and both sides derive a shared symmetric session key via (EC)DHE for the encrypted connection that follows; session resumption skips the full handshake on reconnect.',
  whyItExists: [
    'Symmetric encryption needs a securely shared key before it can be used',
    'Certificate verification prevents man-in-the-middle attacks by proving server identity',
    'Session resumption avoids repeating the full handshake cost on every reconnect',
  ],
  examples: [
    "Browsers verifying a website's certificate chain up to a trusted root CA",
    "TLS 1.3's 1-RTT handshake reducing HTTPS connection setup latency versus TLS 1.2",
  ],
  whenNotToUse:
      'Do not disable certificate validation to remove handshake failures or latency. Reuse connections and fix trust configuration instead.',

  color: 0xFF9DD8FF,
);

const websocketProtocol = Concept(
  id: 'websocket-protocol',
  name: 'WebSocket protocol',
  category: ConceptCategory.networking,
  definition:
      'A protocol that upgrades an HTTP connection into a persistent, full-duplex channel for real-time bidirectional messaging.',
  eli5Definition:
      'Instead of mailing a letter and waiting for a reply letter each time, you are on an open phone line where either side can talk anytime.',
  technicalDefinition:
      'A WebSocket connection starts as an HTTP request with an Upgrade header, then switches protocols to a lightweight framed TCP connection that stays open, letting the server push data without the client polling. Servers must track open connections statefully, which complicates horizontal scaling compared to stateless HTTP.',
  whyItExists: [
    'HTTP polling for real-time updates wastes requests and adds latency',
    'Server-push needs a channel the server can write to anytime',
    'A single long-lived connection is cheaper than repeated connection setup/teardown',
  ],
  examples: [
    'Slack and Discord using WebSockets for real-time message delivery',
    'Trading platforms streaming live price ticks over a WebSocket feed',
  ],
  whenNotToUse:
      'Unnecessary for infrequent updates; a periodic poll or long-poll is simpler to operate and scale than stateful persistent connections.',
  tools: ['API Gateway WebSocket', 'Socket.IO'],
  color: 0xFFFFBF69,
);

const grpc = Concept(
  id: 'grpc',
  name: 'gRPC',
  category: ConceptCategory.networking,
  definition:
      'A binary RPC framework built on HTTP/2 and Protocol Buffers, used for fast, strongly-typed communication between internal services.',
  eli5Definition:
      'Sending a pre-agreed, compact shorthand note between two people who both memorized the same code book, instead of writing out a full sentence in plain English every time.',
  technicalDefinition:
      'gRPC serializes messages with Protocol Buffers (a compact binary format with a strict, versioned schema) and multiplexes many concurrent calls over a single HTTP/2 connection, supporting unary, server-streaming, client-streaming, and bidirectional-streaming RPCs. Compared to JSON-over-REST, this gives smaller payloads and lower serialization overhead, at the cost of being harder to debug with a browser or curl and requiring generated client/server stubs from a shared .proto schema.',
  whyItExists: [
    'JSON/REST serialization and HTTP/1.1 connection overhead add up at the volume of internal service-to-service traffic',
    'Strongly-typed, code-generated contracts catch integration mismatches at compile time instead of at runtime',
    'Native support for streaming RPCs suits use cases like live telemetry or chunked file transfer that REST handles awkwardly',
  ],
  examples: [
    "Google's internal services communicating almost exclusively over gRPC (originally Stubby)",
    'Kubernetes API machinery and etcd using gRPC for internal component communication',
  ],
  whenNotToUse:
      'Avoid for public-facing or browser-facing APIs where broad HTTP tooling, human-readable payloads, and easy debugging matter more than raw throughput; REST or GraphQL fits better there.',
  tools: ['gRPC and Protobuf', 'Envoy'],
  color: 0xFFFF8FAB,
);

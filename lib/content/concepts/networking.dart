import '../concept.dart';

const dnsResolution = Concept(
  id: 'dns-resolution',
  name: 'DNS resolution',
  summary:
      'Turn a name such as example.com into the address a computer needs to connect.',
  how:
      "Your device asks a resolver. If the answer is not cached, the resolver asks a root server, then the server for .com, then the one that holds the domain's records. Each answer has a lifetime. With 300 seconds, caches may reuse it for five minutes.",
  avoid:
      'Changing a record is not an instant switch. Caches and open connections can keep using the old address, so fast failover needs something more.',
);

const tcpVsUdp = Concept(
  id: 'tcp-vs-udp',
  name: 'TCP vs UDP',
  summary:
      'TCP delivers data complete and in order, while UDP sends separate packets that may be lost or arrive out of order.',
  how:
      'TCP sets up a connection, numbers the bytes and resends what is lost. A file download needs this. UDP just sends. A voice call can skip a lost 20 millisecond slice instead of waiting for it, which would delay everything behind it.',
  avoid:
      'UDP is not automatically faster. If you need delivery, order or a fair sending rate, you must build them or use a protocol such as QUIC.',
);

const tlsHandshake = Concept(
  id: 'tls-handshake',
  name: 'TLS handshake',
  summary:
      'The opening exchange where a client checks who the server is and both agree on keys to encrypt the connection.',
  how:
      'In TLS 1.3 the client sends its half of a key exchange. The server replies with its half, a certificate and proof that it holds the matching private key. This takes one round trip. On a 100 ms link, that adds 100 ms after TCP has connected.',
  avoid:
      'It protects data on the way, not after it arrives. Never turn off certificate checks to silence an error.',
);

const websocketProtocol = Concept(
  id: 'websocket-protocol',
  name: 'WebSocket protocol',
  summary:
      'A connection that stays open so both the server and the client can send messages at any time.',
  how:
      'It usually starts as an HTTP request that asks to upgrade. After that, either side sends small messages over the same connection. A live cricket page gets each ball the moment it happens, without asking the server every second.',
  avoid:
      'For rare updates, polling is easier. Open connections use server memory, break on weak networks and deploys, and do not replay missed messages.',
);

const grpc = Concept(
  id: 'grpc',
  name: 'gRPC',
  summary:
      'A way for one program to call functions in another over HTTP/2, with message shapes agreed in advance.',
  how:
      "You describe the calls and messages in a .proto file and generate code for each language. Messages travel as compact binary Protocol Buffers. Many calls share one connection, and either side can stream, for example a driver's position every second.",
  avoid:
      'Browsers cannot speak plain gRPC and need gRPC-Web with a proxy or server support. Binary messages are harder to read by hand.',
);

const connectionDraining = Concept(
  id: 'connection-draining',
  name: 'Connection draining',
  summary:
      'Before removing a server, stop sending it new requests and give the ones in progress time to finish.',
  how:
      'During a deploy, the load balancer marks a server as draining. New requests go elsewhere. A payment that started two seconds earlier still completes. When nothing is left, or a time limit such as 30 seconds passes, the server stops.',
  avoid:
      'It does not save requests that outlast the time limit or die in a crash. Long lived connections need to be told to reconnect.',
);

const idleTimeouts = Concept(
  id: 'idle-timeouts',
  name: 'Idle connection timeout',
  summary:
      'How long one side keeps a quiet connection open. The side that sends requests should give up first.',
  how:
      'A photo app keeps a quiet connection for 30 seconds. The photo server keeps its end for 60. The app starts every request, and it lets go before the server does. So it does not send into a connection that is being closed for being quiet.',
  avoid:
      'Good limits do not cover crashes, restarts or cut cables, so callers still need a safe way to try again. Long limits tie up memory for people who have left.',
);

const headOfLineBlocking = Concept(
  id: 'head-of-line-blocking',
  name: 'Head-of-line blocking',
  summary:
      'One delayed item holds up everything behind it in the same ordered line, even what has already arrived.',
  how:
      'A mail app loads ten messages over one TCP connection. A packet from message two is lost. Three to ten are already on the phone, but TCP hands data over in order, so they wait. HTTP/3 keeps a separate order for each request.',
  avoid:
      'When later items need the earlier ones, such as the words of one message, a single order is what you want.',
);

const serverSentEvents = Concept(
  id: 'server-sent-events',
  name: 'Server-sent events',
  summary:
      'The browser makes one request, and the server keeps the answer open, adding a message whenever something changes.',
  how:
      'A parcel page opens the stream in the morning. At 14:10 the server writes "Out for delivery" and the page shows it. If the connection drops, the browser connects again by itself.',
  avoid:
      'Messages only go from server to browser. Over HTTP/1.1 a browser allows about six connections to one site, so a few open tabs can use them all.',
);

const resumableUploads = Concept(
  id: 'resumable-uploads',
  name: 'Resumable uploads',
  summary:
      'After a break, the sender asks how much has arrived and sends only the rest.',
  how:
      'A phone sends a 2 GB video, and the server saves it as it comes. The link drops at 1.4 GB. The phone asks where to continue and sends the last 0.6 GB. The tus protocol and Google Cloud Storage both offer this.',
  avoid:
      'It does not make the link any faster. The server also has to keep half-finished files, and delete those nobody comes back for.',
);

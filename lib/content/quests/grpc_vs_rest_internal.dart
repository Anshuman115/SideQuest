import '../concepts/architecture.dart';
import '../concepts/networking.dart';
import '../side_quest.dart';

const grpcVsRestInternal = SideQuest(
  id: 'grpc-vs-rest-internal',
  topic: 'NETWORKING',
  minutes: 4,
  title: 'A million internal calls a minute. Is JSON now the bottleneck?',
  hook:
      'A million internal calls cross your network every minute.\n\nThe services are fast. The payloads are not.\n\nIs JSON now the bottleneck, or are you optimizing the wrong hop?',
  question: 'When is a binary internal protocol worth the trade-off?',
  options: [
    QuestOption(
      id: 'always-grpc',
      label:
          'Always switch to gRPC for internal calls; it is strictly better than REST in every way.',
      feedback:
          "gRPC's binary payloads and generated stubs make it harder to debug with a browser or curl, and it requires a shared .proto schema pipeline; real costs that make 'strictly better' the wrong framing for every case.",
    ),
    QuestOption(
      id: 'volume-justifies-grpc',
      label:
          'Choose it when benchmarks show meaningful encoding or bandwidth savings, or when typed contracts, streaming, deadlines, and generated clients justify its tooling costs.',
      isCorrect: true,
      feedback:
          'Right. Compare equivalent transports and the actual workload. High volume alone does not prove that migration cost will pay back.',
    ),
    QuestOption(
      id: 'never-matters',
      label:
          'It never matters; network latency dominates so completely that serialization format is noise.',
      feedback:
          "At genuinely high internal call volume, serialization and connection-setup overhead is a measurable, real cost; companies like Google standardized internally on gRPC's predecessor specifically because this overhead was not noise at their scale.",
    ),
  ],
  answer:
      'Benchmark equivalent implementations. Protobuf can reduce payload size and encoding CPU, while gRPC adds typed RPC contracts, streaming, deadlines, status semantics, and HTTP/2 multiplexing. REST and JSON can also use persistent HTTP/1.1 connections or HTTP/2, so connection reuse alone is not a gRPC advantage. The tradeoff is a stricter schema workflow and specialized debugging, proxy, browser, and observability tooling.',
  eli5:
      'Two coworkers who talk to each other constantly develop their own compact shorthand and abbreviations that only they understand; much faster than writing full sentences every time, but useless if a new person needs to read the notes without being taught the shorthand first.',
  engineering:
      'Define and lint a versioned `.proto`, preserve field numbers, and make schema changes backward compatible. Consumers only need regenerated stubs when they use the new contract surface; compatible additions do not require a coordinated redeploy. Reuse long-lived channels, set deadlines, propagate cancellation, configure load balancing, and benchmark unary versus streaming calls. Tools such as grpcurl and gRPC-aware telemetry restore much of the visibility lost from plain JSON, while gRPC-Web or a translation layer is needed for browser clients.',
  architecture: [
    ArchitectureStep(
      'Typed client stub',
      'Applies a versioned Protobuf contract and request deadline.',
    ),
    ArchitectureStep(
      'HTTP/2 RPC transport',
      'Multiplexes calls and supports streaming where the workload needs it.',
    ),
    ArchitectureStep(
      'gRPC service',
      'Decodes compact messages and exposes typed RPC methods.',
    ),
    ArchitectureStep(
      'Compatibility policy',
      'Allows additive field evolution while preventing unsafe schema reuse.',
    ),
  ],
  concepts: [grpc, microservices],
  scaleTwist:
      'A new internal debugging tool needs to inspect live traffic between these two services for an incident, the way you would with curl against a REST endpoint. What tooling do you need to build or adopt to get equivalent visibility into gRPC traffic?',
  tradeoff:
      'gRPC can reduce encoding and bandwidth costs and adds a strong RPC contract, but it requires generated stubs and specialized tooling. It is worthwhile when measured benefits or streaming semantics justify that operational cost, including some public APIs when their client ecosystem supports it.',
  interviewFollowup:
      'How would you migrate a live, high-traffic REST endpoint to gRPC without a coordinated flag-day cutover across every calling service?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'gRPC official documentation',
      'https://grpc.io/docs/what-is-grpc/introduction/',
    ),
    Source(
      'Google, "gRPC Motivation and Design Principles"',
      'https://grpc.io/blog/principles/',
    ),
  ],
);

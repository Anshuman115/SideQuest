import '../concepts/observability.dart';
import '../concepts/scalability.dart';
import '../side_quest.dart';

const loadBalancerChoice = SideQuest(
  id: 'load-balancer-choice',
  topic: 'NETWORKING',
  minutes: 3,
  title: 'Can your load balancer read the URL, or only the packet?',
  hook:
      'Traffic is balanced.\n\nOne server is at 95% CPU while another sits at 12%.\n\nThe load balancer says everything is fine.\n\nWhat did it actually measure?',
  question: 'What should a load balancer measure before routing?',
  options: [
    QuestOption(
      id: 'no-real-difference',
      label:
          'There is no real difference; both just spread traffic across servers.',
      feedback:
          'The layer at which a load balancer operates determines what information it can use to route and what features it can offer.',
    ),
    QuestOption(
      id: 'l4-vs-l7-visibility',
      label: 'L4 sees transport data. L7 can route by HTTP fields.',
      isCorrect: true,
      feedback:
          'Correct. Application-protocol visibility enables content-based routing. TLS termination itself is not exclusive to L7.',
    ),
    QuestOption(
      id: 'l7-skips-handshake',
      label: 'L7 is always faster because it skips the TCP handshake.',
      feedback:
          'L7 balancers still operate over TCP connections; they add processing overhead for HTTP parsing, they do not skip transport-layer setup.',
    ),
  ],
  answer:
      'An L4 load balancer routes using connection and transport metadata such as addresses, ports, and protocol. An L7 proxy parses an application protocol such as HTTP and can route by host, path, method, query, or headers. TLS termination is an independent capability and can exist at either layer; application-aware routing requires L7 visibility.',
  eli5:
      'L4 is a mail sorter who only reads the street address on the envelope; L7 is a mail sorter who actually opens the envelope and routes based on what is written inside.',
  engineering:
      'An L4 balancer such as AWS NLB distributes TCP, UDP, or TLS flows without parsing HTTP paths. An L7 proxy such as ALB or Envoy can terminate or proxy HTTP and route using supported request attributes. AWS NLB can also terminate TLS with a TLS listener, while a TCP listener can pass encrypted bytes through. L7 parsing enables richer policy but consumes more processing per request.',
  architecture: [
    ArchitectureStep(
      'Client connection',
      'Carries transport and, when visible, application-protocol metadata.',
    ),
    ArchitectureStep(
      'L4 load balancer',
      'Routes using addresses, ports, protocol, and connection state.',
    ),
    ArchitectureStep(
      'L7 load balancer',
      'Parses protocols such as HTTP and can route by host, path, method, query, or headers.',
    ),
    ArchitectureStep(
      'Service pool',
      'Receives traffic according to health and routing policy.',
    ),
  ],
  concepts: [loadBalancing, healthChecks, consistentHashing],
  scaleTwist:
      'You need to route based on a custom authentication header to send enterprise customers to a dedicated fleet. Which layer does that require?',
  tradeoff:
      'L7 balancing offers far richer routing and observability but costs more CPU per request and adds a layer that must itself be scaled and kept highly available.',
  interviewFollowup:
      'Why might you put an L4 load balancer in front of your L7 load balancers instead of exposing the L7 layer directly to the internet?',
  status: VerificationStatus.publiclyDocumented,
  state: PublicationState.quarantined,
  problem:
      'The story is about one overloaded server. The answer compares two kinds of load balancer, and that choice would not fix it.',
  sources: [
    Source(
      'AWS documentation: Elastic Load Balancing (ALB vs NLB)',
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/what-is-load-balancing.html',
    ),
  ],
);

const sourceUrls = <String, String>{
  'Stripe API documentation: Idempotent requests':
      'https://docs.stripe.com/api/idempotent_requests',
  'Stripe Engineering Blog: Scaling your API with rate limiters':
      'https://stripe.com/blog/rate-limiters',
  'Twitter Engineering Blog: Timelines at scale':
      'https://blog.x.com/engineering/en_us/a/2012/caching-with-twemcache',
  'Raft Consensus Algorithm paper (Ongaro and Ousterhout)':
      'https://raft.github.io/raft.pdf',
  'Raft consensus paper (Ongaro & Ousterhout)':
      'https://raft.github.io/raft.pdf',
  'etcd documentation: Raft': 'https://etcd.io/docs/v3.5/learning/why/',
  'etcd Raft implementation documentation': 'https://github.com/etcd-io/raft',
  'Amazon Dynamo paper: consistent hashing for partitioning':
      'https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf',
  'AWS documentation: Elastic Load Balancing (ALB vs NLB)':
      'https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/what-is-load-balancing.html',
  'AWS CloudFront documentation: Cache behavior and freshness':
      'https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html',
  'Gilbert and Lynch paper: Brewer’s conjecture and CAP':
      'https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf',
  'Daniel Abadi paper: PACELC consistency and latency tradeoffs':
      'https://www.cs.umd.edu/~abadi/papers/abadi-pacelc.pdf',
  'Debezium documentation: Change Data Capture':
      'https://debezium.io/documentation/reference/stable/',
  'Debezium documentation: PostgreSQL delivery guarantees':
      'https://debezium.io/documentation/reference/stable/connectors/postgresql.html#postgresql-when-things-go-wrong',
  'Netflix Tech Blog: DBLog / CDC at Netflix':
      'https://netflixtechblog.com/dblog-a-generic-change-data-capture-framework-69351fb9099b',
  'OpenTelemetry documentation':
      'https://opentelemetry.io/docs/concepts/observability-primer/',
  'Google Dapper paper: large-scale distributed systems tracing infrastructure':
      'https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/',
  'Netflix Tech Blog: Hystrix and fault tolerance':
      'https://github.com/Netflix/Hystrix/wiki',
  'Resilience4j documentation: CircuitBreaker':
      'https://resilience4j.readme.io/docs/circuitbreaker',
  'Michael Nygard: Release It! (Circuit Breaker pattern)':
      'https://pragprog.com/titles/mnee2/release-it-second-edition/',
  'Stripe Engineering Blog: Designing robust APIs with idempotency':
      'https://stripe.com/blog/idempotency',
  'AWS documentation: SNS/SQS at-least-once delivery':
      'https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/standard-queues-at-least-once-delivery.html',
  'Stripe documentation: Handle duplicate webhook events':
      'https://docs.stripe.com/webhooks#handle-duplicate-events',
  'AWS Prescriptive Guidance: Transactional outbox pattern':
      'https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html',
  'Apache Cassandra architecture documentation':
      'https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html',
  'SWIM gossip protocol paper':
      'https://www.cs.cornell.edu/projects/Quicksilver/public_pdfs/SWIM.pdf',
  'Istio performance and scalability documentation':
      'https://istio.io/latest/docs/ops/deployment/performance-and-scalability/',
  'Envoy proxy architecture overview':
      'https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/arch_overview',
  'Martin Kleppmann, "How to do distributed locking"':
      'https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html',
  'Google Chubby lock service paper':
      'https://research.google/pubs/the-chubby-lock-service-for-loosely-coupled-distributed-systems/',
  'Netflix Technology Blog, Chaos Engineering':
      'https://netflixtechblog.com/the-netflix-simian-army-16e57fbab116',
  'Principlesofchaos.org': 'https://principlesofchaos.org/',
  'Netflix Technology Blog, "Automated Canary Analysis"':
      'https://netflixtechblog.com/automated-canary-analysis-at-netflix-with-kayenta-3260bc7acc69',
  'Stripe API versioning documentation': 'https://docs.stripe.com/upgrades',
  'Facebook Engineering, Dataloader library documentation':
      'https://github.com/graphql/dataloader',
  'GraphQL DataLoader documentation': 'https://github.com/graphql/dataloader',
  'gRPC official documentation':
      'https://grpc.io/docs/what-is-grpc/introduction/',
  'Google, "gRPC Motivation and Design Principles"':
      'https://grpc.io/blog/principles/',
  'PgBouncer documentation': 'https://www.pgbouncer.org/usage.html',
  'HikariCP wiki, "About Pool Sizing"':
      'https://github.com/brettwooldridge/HikariCP/wiki/About-Pool-Sizing',
  'AWS Architecture Blog, "Exponential Backoff and Jitter"':
      'https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/',
  'AWS Lambda documentation, "Understanding Lambda function scaling"':
      'https://docs.aws.amazon.com/lambda/latest/dg/lambda-concurrency.html',
  'Kubernetes documentation, "Node-pressure Eviction"':
      'https://kubernetes.io/docs/concepts/scheduling-eviction/node-pressure-eviction/',
  'Kubernetes documentation, "Managing Resources for Containers"':
      'https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/',
  'Amazon DynamoDB Global Tables consistency modes':
      'https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/GlobalTables.html',
  'Riak documentation, "Data Types"':
      'https://docs.riak.com/riak/kv/latest/developing/data-types/',
  'Uber Marketplace, "How does Uber match riders with drivers?"':
      'https://www.uber.com/us/en/marketplace/matching/',
  'Netflix Technology Blog: recommendation systems':
      'https://netflixtechblog.com/system-architectures-for-personalization-and-recommendation-e081aa94b5d8',
  'Dropbox Tech Blog: sync engine design':
      'https://dropbox.tech/infrastructure/rewriting-the-heart-of-our-sync-engine',
  'Dropbox Help, "What is a conflicted copy?"':
      'https://help.dropbox.com/organize/conflicted-copy',
  'Redis documentation, sorted sets and ZRANK':
      'https://redis.io/docs/latest/commands/zrank/',
  'Kubernetes documentation, "CronJob limitations"':
      'https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/#cronjob-limitations',
  'OpenRTB protocol specification': 'https://iabtechlab.com/standards/openrtb/',
  'Google Ad Manager real-time bidding docs':
      'https://developers.google.com/authorized-buyers/rtb/get-started/request-guide',
  'Meta, PDQ and TMK+PDQF photo and video matching':
      'https://about.fb.com/news/2019/08/open-source-photo-video-matching/',
  'Prometheus documentation, local storage retention':
      'https://prometheus.io/docs/prometheus/latest/storage/',
  'Thanos documentation, downsampling and retention':
      'https://thanos.io/tip/components/compact.md/#downsampling-resolution-and-retention',
  'M3DB engineering blog (Uber)': 'https://www.uber.com/blog/m3/',
  'Valve Developer Community: Source Multiplayer Networking':
      'https://developer.valvesoftware.com/wiki/Source_Multiplayer_Networking',
  'Elastic Filebeat documentation, persistent queue':
      'https://www.elastic.co/guide/en/beats/filebeat/current/configuring-internal-queue.html',
  'Grafana Loki documentation': 'https://grafana.com/docs/loki/latest/',
  'Uber Marketplace, "How surge pricing works"':
      'https://www.uber.com/us/en/marketplace/pricing/surge-pricing/',
  'Firebase documentation, "Scale FCM delivery"':
      'https://firebase.google.com/docs/cloud-messaging/scale-fcm',
  'Apple documentation, "Sending notification requests to APNs"':
      'https://developer.apple.com/documentation/usernotifications/sending-notification-requests-to-apns',
  'Garcia-Molina and Salem, "Sagas"': 'https://doi.org/10.1145/38714.38742',
  'Kubernetes documentation, "Pod Lifecycle and termination"':
      'https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-termination',
  'Kubernetes documentation, "EndpointSlices and terminating endpoints"':
      'https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/#terminating-endpoints',
  'Martin Fowler, "Parallel Change"':
      'https://martinfowler.com/bliki/ParallelChange.html',
  'LaunchDarkly documentation, "Percentage rollouts"':
      'https://launchdarkly.com/docs/home/releases/percentage-rollouts',
  'Istio documentation, "Identity and certificate management"':
      'https://istio.io/latest/docs/concepts/security/#identity-and-certificate-management',
  'Istio documentation, "Plug in CA Certificates"':
      'https://istio.io/latest/docs/tasks/security/cert-management/plugin-ca-cert/',
  'AWS Lambda documentation, "Execution environment lifecycle"':
      'https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtime-environment.html',
  'AWS Lambda documentation, "VPC networking with Hyperplane ENIs"':
      'https://docs.aws.amazon.com/lambda/latest/dg/configuration-vpc.html',
};

import '../concepts/architecture.dart';
import '../concepts/distributed_systems.dart';
import '../concepts/networking.dart';
import '../concepts/security.dart';
import '../side_quest.dart';

const mtlsRotationOutage = SideQuest(
  id: 'mtls-rotation-outage',
  topic: 'SECURITY',
  minutes: 4,
  title:
      "At 2am, every service in the mesh starts refusing every other service's connections at once. No deploy happened. What broke?",
  hook:
      'Nothing was deployed in the last six hours.\n\nNo config changed.\n\nThen, within the same one-minute window, service-to-service calls across the entire mesh start failing with a TLS handshake error, as if every service simultaneously stopped trusting every other service.',
  question: 'How do you rotate service certificates without an outage?',
  options: [
    QuestOption(
      id: 'ddos-attack',
      label:
          'A DDoS attack against the mesh overwhelmed every service at the same time.',
      feedback:
          'A DDoS attack would show up as resource exhaustion and dropped connections under load, not specifically as TLS handshake failures happening in a synchronized window with no preceding traffic spike.',
    ),
    QuestOption(
      id: 'cert-rotation-pipeline-failure',
      label:
          'A shared intermediate CA or trust bundle expired or rotated without overlap, so every workload certificate chain became invalid at once.',
      isCorrect: true,
      feedback:
          'Exactly. A shared trust anchor can invalidate otherwise healthy leaf certificates simultaneously. Failed leaf renewal usually creates a rolling outage unless their issuance times were synchronized.',
    ),
    QuestOption(
      id: 'control-plane-crash',
      label:
          'A brief control-plane restart immediately terminated every already-running sidecar.',
      feedback:
          'Sidecars normally continue with last-known configuration and still-valid certificates during a brief restart. A prolonged issuance outage can later cause expiry failures, but it does not immediately terminate sidecars.',
    ),
  ],
  answer:
      'A failure beginning across the whole mesh in one narrow window points to shared trust material: an intermediate CA expired, or a trust-bundle rotation removed the old signer before workloads received chains from the new one. Each workload may still hold an unexpired leaf certificate, but peers reject its chain. A leaf-certificate renewal outage is also serious, although staggered leaf expiries usually produce a widening failure wave rather than one simultaneous cliff.',
  eli5:
      'Every employee has a valid badge, but every door is told to stop trusting the office that signed those badges. The badges did not all break; their shared chain of trust did.',
  engineering:
      'In Istio, the workload agent creates a key and signing request, obtains a signed certificate through istiod, and supplies the key and chain to Envoy through SDS. Safe CA rotation distributes a trust bundle containing old and new roots or intermediates, rotates workload chains, verifies adoption, and only then removes the old trust. Monitor expiry and renewal success for leaf and CA certificates, trust-bundle versions across workloads, CSR error rates, and handshake failure reasons. Alert thresholds should be based on renewal margin and recovery time rather than one hard-coded number.',
  architecture: [
    ArchitectureStep(
      'Certificate authority',
      'Issues workload identities through a managed root and intermediate chain.',
    ),
    ArchitectureStep(
      'Overlapping trust bundles',
      'Distribute new trust before old certificates or intermediates expire.',
    ),
    ArchitectureStep(
      'Sidecar certificate delivery',
      'Refreshes workload certificates and presents the valid chain to the proxy.',
    ),
    ArchitectureStep(
      'Peer verification',
      'Accepts both trust generations during rotation, then removes the old one.',
    ),
  ],
  concepts: [mtls, serviceMesh, tlsHandshake, clockSkew],
  scaleTwist:
      'The rotation pipeline is fixed and redeployed, but a subset of pods still fail handshakes because their local clock had drifted enough that their new, valid-by-timestamp certificate appears not-yet-valid to peers checking against their own (differently drifted) clock. How does this connect mTLS rotation failures back to clock skew as a root cause?',
  tradeoff:
      'Short-lived certificates reduce the useful life of a stolen credential, but require reliable renewal with enough overlap and recovery margin. Longer lifetimes tolerate longer issuer outages but increase exposure after compromise.',
  interviewFollowup:
      'How would you design alerting to catch a silently-failing certificate rotation pipeline hours before any certificate actually expires, rather than after the outage starts?',
  status: VerificationStatus.publiclyDocumented,
  sources: [
    Source(
      'Istio documentation, "Identity and certificate management"',
      'https://istio.io/latest/docs/concepts/security/#identity-and-certificate-management',
    ),
    Source(
      'Istio documentation, "Plug in CA Certificates"',
      'https://istio.io/latest/docs/tasks/security/cert-management/plugin-ca-cert/',
    ),
  ],
);

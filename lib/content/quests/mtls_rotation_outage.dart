import '../concepts/networking.dart';
import '../concepts/security.dart';
import '../picture.dart';
import '../quest.dart';

const mtlsRotationOutage = Quest(
  title: 'Changing the root at night',
  domain: Domain.security,
  level: 3,
  concept: mtls,
  related: [tlsHandshake],
  scene: Scene(
    id: 'mtls-rotation-outage',
    story:
        "A hospital runs 30 services. When two of them talk, each shows a certificate and checks who signed the other one. All are signed by the hospital's own root certificate, which expires next month. You have to move everyone to a new root.",
    facts: [
      'Each service has one certificate and a list of trusted roots. The list can hold two.',
      'A rollout restarts one service at a time, drops no calls and takes an hour.',
      'Nurses use the system all night, every night.',
    ],
    question: 'How do you change roots without an outage?',
    choices: [
      Choice(
        'swap-in-one-rollout',
        'In one rollout, give each service a new certificate and only the new root.',
        verdict: Verdict.breaks,
        result: 'Updated and waiting services cannot talk.',
        because:
            'Each sees a certificate from a root it does not know, and refuses. For most of the hour the hospital is split in two groups.',
        picture: Holders('Halfway through the rollout', [
          Holder('Updated service', [
            'Certificate from the new root',
            'Trusts only the new root',
          ], tone: Tone.bad),
          Holder('Waiting service', [
            'Certificate from the old root',
            'Trusts only the old root',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'trust-both-first',
        'Add the new root to every list. Then change certificates. Then remove the old.',
        verdict: Verdict.fits,
        result: 'No call fails. It takes three rollouts.',
        because:
            'At every moment, whichever certificate a service shows, the service checking it trusts the root behind it. Old and new certificates work side by side.',
        picture: Holders('Halfway through changing certificates', [
          Holder('Updated service', [
            'Certificate from the new root',
            'Trusts old and new roots',
          ], tone: Tone.good),
          Holder('Waiting service', [
            'Certificate from the old root',
            'Trusts old and new roots',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'restart-all-together',
        'Stop all 30, give each a new certificate and root, then start them together.',
        verdict: Verdict.breaks,
        result: 'The whole hospital is down while 30 services start.',
        because:
            'Old and new services never meet, so nothing is refused. But nurses are working, and one service that will not start stretches the wait.',
      ),
      Choice(
        'checks-off-overnight',
        'Turn certificate checks off for a night, swap everything, then turn them on.',
        verdict: Verdict.costs,
        result: 'No call fails, and for hours nobody is checked.',
        because:
            'Anything that reaches the network can pose as the pharmacy or ask for patient records. You traded an outage for an open door.',
      ),
    ],
  ),
  takeaway:
      'Teach everyone to trust the new root before anyone uses it, and remove the old one last.',
  limit:
      'This keeps the old root trusted for a while. If its private key has been stolen, that window lets the thief in, and a short outage may be the better deal.',
  alternative:
      'If the system may close for maintenance, restarting everything together is one step instead of three, with no mixed state to reason about.',
  why: [
    Explanation(
      "Why does each side need the other's root?",
      'This is mutual TLS. A normal website shows its certificate and the visitor checks it. Here both sides show one and both check, so a missing root on either end stops the call.',
    ),
    Explanation(
      'Why start a month before the old root expires?',
      'Three rollouts take time, and one of them may need to pause. Every halfway state in this order still works, so pausing is safe while the old root is valid.',
    ),
    Explanation(
      'Why is this change so easy to get wrong?',
      'Service certificates are often renewed by software, many times a year. A root lasts for years, so the person replacing it has often never done it before.',
    ),
  ],
  twist: Scene(
    id: 'when-to-drop-old-root',
    story:
        "Every service now trusts both roots. A small agent has written new certificates to all 30 services' disks. No call has failed for a week. Monthly billing, quiet until the 1st, is one of the 30.",
    facts: [
      'A service loads its certificate only when it starts.',
      'A change to the list of trusted roots takes effect at once, with no restart.',
    ],
    question: 'What do you check before removing the old root?',
    choices: [
      Choice(
        'week-without-errors',
        'That no call has failed for a whole week.',
        verdict: Verdict.breaks,
        result: 'Billing is refused on the 1st.',
        because:
            'Both roots are still trusted, so an old certificate is accepted like a new one. The week would look the same if no service had loaded its new file.',
        onlyIf: 'billing has not restarted since the new file arrived',
      ),
      Choice(
        'files-on-disk',
        'That the agent reports the new file on all 30.',
        verdict: Verdict.breaks,
        result: 'Services that never restarted are refused.',
        because:
            'The agent knows what is on disk. It does not know what a running program loaded months ago.',
        onlyIf: 'a service has not restarted since the file arrived',
        picture: Holders('A service that has not restarted', [
          Holder('On its disk', ['New certificate']),
          Holder('In its memory', [
            'Old certificate, still in use',
          ], tone: Tone.bad),
        ]),
      ),
      Choice(
        'ask-what-is-loaded',
        'Which certificate each running service has actually loaded.',
        verdict: Verdict.fits,
        result: 'Any service still on the old one shows up.',
        because:
            'You see what the other services will see. Restart the ones left behind, check again, and only then remove the old root.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'login-signing-key-change',
      story:
          'A login server signs a token for each user. Twelve apps check the signature with a public key they download from the server. The server must start signing with a new key.',
      facts: [
        'Each app downloads the key list when it starts, and then once an hour.',
        'The list can hold several keys, and each token names its key.',
      ],
      question: 'How do you switch without turning anyone away?',
      choices: [
        Choice(
          'publish-and-sign-together',
          'Publish the new key and start signing with it at the same moment.',
          verdict: Verdict.breaks,
          result: 'Users with new tokens are turned away.',
          because:
              'An app that downloaded the list 20 minutes ago does not have the new key, and will not look again for 40 minutes.',
        ),
        Choice(
          'publish-wait-then-sign',
          'Publish the new key, wait over an hour, then sign with it.',
          verdict: Verdict.fits,
          result: 'Nobody is turned away.',
          because:
              'By then every app holds both keys. Keep the old key on the list until the last token it signed has expired.',
        ),
        Choice(
          'ask-teams-to-restart',
          'Publish it, ask all 12 teams to restart their apps, then sign with it.',
          verdict: Verdict.costs,
          result: 'It works once 12 teams have found the time.',
          because:
              'Every app has the key before the first new token. But your change now waits on 12 other calendars, when an hour of waiting does the same.',
        ),
      ],
    ),
    Scene(
      id: 'ferry-ticket-signing-key',
      story:
          "A ferry company's gate scanners check each ticket's signature with a key stored on the scanner. Scanners get updates only when docked. The company must move to a new signing key.",
      facts: [
        'Tickets already sold stay valid for 30 days.',
        'A scanner can hold two keys.',
        'Spare scanners can go a week without being docked.',
      ],
      question: 'How do you make the change?',
      choices: [
        Choice(
          'replace-key-then-sign',
          'Replace the old key on scanners as they dock, then sign with the new one.',
          verdict: Verdict.breaks,
          result: 'Tickets bought last week are refused at the gate.',
          because:
              'They were signed with the old key, and an updated scanner no longer has it. Some still have weeks left on them.',
        ),
        Choice(
          'add-key-then-sign',
          'Add the new key beside the old, and sign with it once every scanner has both.',
          verdict: Verdict.fits,
          result: 'Old and new tickets both scan.',
          because:
              'Even the spares have the key before the first new ticket exists. Remove the old key 30 days after the last old ticket was sold.',
        ),
        Choice(
          'sign-now-update-later',
          'Sign with the new key today, and add it to scanners as they dock.',
          verdict: Verdict.breaks,
          result: 'New tickets are refused at some gates.',
          because:
              'A scanner learns the key only when docked. A spare brought out this week has never heard of it.',
          onlyIf:
              'a passenger reaches a scanner that has not docked since the change',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Kubernetes: manual rotation of CA certificates',
      'https://kubernetes.io/docs/tasks/tls/manual-rotation-of-ca-certificates/',
    ),
  ],
);

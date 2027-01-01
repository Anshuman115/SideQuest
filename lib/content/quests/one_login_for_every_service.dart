import '../concepts/access.dart';
import '../picture.dart';
import '../quest.dart';

const oneLoginForEveryService = Quest(
  title: '3 a.m., the wrong table',
  domain: Domain.security,
  level: 2,
  concept: leastPrivilege,
  related: [auditTrail, secretRotation],
  scene: Scene(
    id: 'one-login-for-every-service',
    story:
        'Every night at 3 a.m. a housing association\'s newsletter service clears out its old rows. Tonight a typo in its settings names the wrong table. It deletes 14,000 rent records instead.',
    facts: [
      'Eight services use the same database login, which owns every table.',
      'The newsletter reads tenants\' names and emails. It writes only to its own two tables.',
    ],
    question: 'What would have kept the typo away from the rent records?',
    choices: [
      Choice(
        'logins-without-drop',
        'Give each service its own login that cannot drop or alter tables.',
        verdict: Verdict.breaks,
        result: 'Every table is still there. The rent rows are gone.',
        because:
            'The typo deletes rows. This login may still do that in every table, because the services need it in some.',
        picture: Messages(
          'The newsletter login cannot drop tables',
          actors: ['Newsletter', 'Database'],
          signals: [
            Signal(0, 1, 'Delete old rows in "rent"'),
            Signal.note(1, 'Deleting rows is allowed'),
            Signal(1, 0, '14,000 rows deleted', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'second-approver',
        'Have a second person approve every change to a service\'s settings.',
        verdict: Verdict.breaks,
        result: 'Two people read the typo. The rent is gone.',
        because:
            'Many typos get caught this way. Here a wrong table name looks like any other table name, and one miss is enough.',
        onlyIf: 'the second person overlooks it too',
      ),
      Choice(
        'server-per-service',
        'Move each service\'s tables to a database server of its own.',
        verdict: Verdict.costs,
        result: 'Rent is safe. You run eight servers.',
        because:
            'The newsletter cannot reach the rent server. But it now needs its own fresh copy of tenants\' emails, and there are eight servers to update and back up.',
      ),
      Choice(
        'login-per-need',
        'Give each service a login that reaches only the tables it uses.',
        verdict: Verdict.fits,
        result: 'The database refuses. No rent record is lost.',
        because:
            'The typo is still there and the clean-up fails with an error. Somebody fixes a setting in the morning.',
        picture: Messages(
          'The newsletter may change only its own two tables',
          actors: ['Newsletter', 'Database'],
          signals: [
            Signal(0, 1, 'Delete old rows in "rent"'),
            Signal.note(1, 'No right to touch "rent"', tone: Tone.good),
            Signal(1, 0, 'Permission denied', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Give every program and person only the access their job uses. A mistake or a break-in then does less harm.',
  limit:
      'Harm inside the allowed area still happens. The rent service can delete rent records with a typo of its own, so you still need backups.',
  alternative:
      'One app that uses every table gains little from several logins. Give it one login that can read and write rows but cannot drop or alter tables.',
  why: [
    Explanation(
      'How do you find out what each service uses?',
      'Read its queries, then run its tests with the new login. A missing right shows up as "permission denied", but only in code that runs. Check rare jobs, such as the month-end one, by hand. Move one service at a time.',
    ),
    Explanation(
      'Why does it matter that the login owns the tables?',
      'In PostgreSQL the owner can drop a table or change its shape, and you cannot take that away from the owner. Keep one login for schema changes, and give the services others.',
    ),
    Explanation(
      'What if a service needs another table later?',
      'Someone adds one line to a script that lives with the code, and a colleague reads it. That is a short wait. In return, the script always shows which service reaches what.',
    ),
  ],
  twist: Scene(
    id: 'newsletter-login-stolen',
    story:
        'Each service now has its own login. A year later, an intruder gets into the newsletter service and copies all that its login can read. The tenants table holds emails, but also bank details and notes on who is ill.',
    facts: [
      'Each issue is emailed, greets the tenant by name and comes in their language.',
      'Unsubscribing sets a mark in the tenants table. No issue may go out after that moment.',
    ],
    question: 'What should the newsletter be able to reach from now on?',
    choices: [
      Choice(
        'read-never-write',
        'The tenants table, for reading only.',
        verdict: Verdict.breaks,
        result: 'The next intruder copies it all again.',
        because:
            'Nothing was changed in this break-in. Bank details and illness notes were read, and reading is still allowed.',
      ),
      Choice(
        'four-columns',
        'The name, email, language and unsubscribed columns of the tenants table.',
        verdict: Verdict.fits,
        result: 'Next time, bank details and illness notes stay put.',
        because:
            'PostgreSQL can grant single columns, once the right to the whole table is gone. Asking for bank details then gets an error. Names and emails can still leak.',
        picture: Holders('What the newsletter login can read', [
          Holder('Before', [
            'Name, email, language, unsubscribed',
            'Bank details, illness notes',
          ], tone: Tone.bad),
          Holder('After', [
            'Name, email, language, unsubscribed',
          ], tone: Tone.good),
        ]),
      ),
      Choice(
        'nightly-copy',
        'A table of its own, with those same four columns copied in each night.',
        verdict: Verdict.breaks,
        result: 'The rest is safe. Some unsubscribers still get mail.',
        because:
            'The login never touches the tenants table. But an issue sent at noon goes to people who unsubscribed at eleven.',
        onlyIf: 'someone unsubscribes on the day of an issue',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'northern-room-loses-power',
      story:
          'A police service lets each dispatcher see calls from their own district only. On Saturday the northern room loses power. Its phones move to the other rooms, but nobody there can open its 30 waiting calls.',
      facts: [
        'An administrator can change rights. That takes about 20 minutes.',
        'A call shows a home address and what happened there.',
        'There are 240 dispatchers in six rooms.',
      ],
      question: 'What do you set up for the next time?',
      choices: [
        Choice(
          'everyone-everything',
          'Give all 240 dispatchers every district all year round, so no room is ever locked out.',
          verdict: Verdict.costs,
          result: 'The 30 calls open. So does everybody\'s address.',
          because:
              'It works on the bad day. On the other 364, one curious dispatcher or stolen login reaches the whole region.',
        ),
        Choice(
          'second-administrator',
          'Put a second administrator on call, so one is always awake.',
          verdict: Verdict.breaks,
          result: '30 callers wait another 20 minutes.',
          because:
              'Somebody picks up sooner, and the change itself still takes 20 minutes. Some of those calls cannot wait that long.',
        ),
        Choice(
          'open-for-two-hours',
          'Let any dispatcher open another district for two hours. A manager reviews it next day.',
          verdict: Verdict.fits,
          result: 'The neighbours read the 30 calls at once.',
          because:
              'Nobody has to be asked first. The access ends by itself, and a dispatcher who opens a district for no reason has to explain it the next day.',
        ),
      ],
    ),
    Scene(
      id: 'riesling-down-the-drain',
      story:
          'A cooling contractor looks after a winery\'s 30 tanks from his workshop, using the manager\'s login. On Tuesday his trainee clicked Drain on tank 9 during a check. 8,000 litres of Riesling went down the floor drain.',
      facts: [
        'He spots a warm tank from his desk and gets its cooler running again, sometimes at night.',
        'The manager\'s login can also drain tanks and pay suppliers.',
      ],
      question: 'What should the contractor work with from now on?',
      choices: [
        Choice(
          'look-only-login',
          'A login that shows every screen and changes nothing.',
          verdict: Verdict.breaks,
          result: 'He watches tank 12 get warm.',
          because:
              'The trainee can do no harm, and the contractor can do no work. Restarting a cooler is a change too.',
          onlyIf: 'a cooler stops while the winery is empty',
        ),
        Choice(
          'confirm-box',
          'The manager\'s login, with a box that asks "Are you sure?" before draining.',
          verdict: Verdict.breaks,
          result: 'One more click, and the tank still drains.',
          because:
              'A trainee in a hurry clicks through boxes. The login can still drain tanks and pay suppliers, and neither is his job.',
          onlyIf: 'someone clicks through the box',
        ),
        Choice(
          'cooler-login',
          'A login that shows temperatures and restarts coolers.',
          verdict: Verdict.fits,
          result: 'Coolers restart at 2 a.m. Drain is refused.',
          because:
              'It matches his two tasks. A slip by the trainee can now restart a cooler that was running fine, and no more.',
        ),
        Choice(
          'staff-do-it',
          'No login. He phones, and winery staff click for him.',
          verdict: Verdict.costs,
          result: 'No wrong clicks from outside. Staff wake at night.',
          because:
              'The tanks are safe from his trainee. Each night fault now wakes two people instead of one.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'PostgreSQL: privileges',
      'https://www.postgresql.org/docs/current/ddl-priv.html',
    ),
    Source(
      'PostgreSQL: GRANT, with column rights',
      'https://www.postgresql.org/docs/current/sql-grant.html',
    ),
  ],
);

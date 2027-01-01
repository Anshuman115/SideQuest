import '../concepts/apis.dart';
import '../concepts/reliability.dart';
import '../picture.dart';
import '../quest.dart';

const twoHundredOkItFailed = Quest(
  title: 'A ticket for 31 June',
  domain: Domain.networking,
  level: 1,
  concept: errorContract,
  related: [retriesAndBackoff, idempotency],
  scene: Scene(
    id: 'two-hundred-ok-it-failed',
    story:
        "Hotels sell boat tour tickets through your API. Hotel A's program has sent the same order, for 31 June, every ten seconds since Friday. Hotel B's program sent a good order while your database was restarting, got a failure, and gave up. Its guest has no ticket.",
    facts: [
      'Every reply has status 200. After a failure the text says "Sorry, something went wrong".',
      'Programs read the replies. No person does.',
      'The hotels will change their programs once, to follow whatever you decide.',
      'A database restart takes about 20 seconds.',
    ],
    question: 'What should your API answer when an order fails?',
    choices: [
      Choice(
        'four-hundred-for-all',
        'Status 400 for every failure, which tells hotels to stop sending the order.',
        verdict: Verdict.breaks,
        result: 'Hotel A stops. Hotel B still loses its ticket.',
        because:
            '400 says that the request was wrong. That is true of 31 June. The order sent during the restart was fine, and it gets the same answer.',
        picture: Messages(
          'Two failures, one answer',
          actors: ['Hotel A', 'Your API', 'Hotel B'],
          signals: [
            Signal(0, 1, 'Order for 31 June'),
            Signal(1, 0, '400'),
            Signal.note(0, 'Stops', tone: Tone.good),
            Signal(2, 1, 'Order for 3 July'),
            Signal(1, 2, '400'),
            Signal.note(2, 'Gives up', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'say-what-is-wrong',
        'Status 200 as now, with a clear sentence such as "31 June does not exist".',
        verdict: Verdict.breaks,
        result: 'Hotel A sends 31 June again ten seconds later.',
        because:
            'A person would understand and stop. A program would need a list of every sentence you might ever write, and what to do about each.',
      ),
      Choice(
        'give-up-after-five',
        'Status 500 for every failure, and hotels stop after five tries.',
        verdict: Verdict.costs,
        result: 'This weekend goes well. A longer fault loses orders.',
        because:
            'Five tries ten seconds apart outlast a 20 second restart. A fault of two minutes does not fit, and hotel A never learns that its date is wrong.',
      ),
      Choice(
        'fix-it-or-wait',
        'Status 422 for an order that has to change, 503 for one to send again.',
        verdict: Verdict.fits,
        result: 'Hotel A stops. Hotel B gets its ticket.',
        because:
            'The number alone tells a program what to do. A 503 can also say how long to wait, such as 30 seconds, and the restart is over by then.',
        picture: Messages(
          'Two failures, two different answers',
          actors: ['Hotel A', 'Your API', 'Hotel B'],
          signals: [
            Signal(0, 1, 'Order for 31 June'),
            Signal(1, 0, '422, change the order'),
            Signal.note(0, 'Stops', tone: Tone.good),
            Signal(2, 1, 'Order for 3 July'),
            Signal(1, 2, '503, wait 30 seconds'),
            Signal.note(2, 'Waits'),
            Signal(2, 1, 'Order for 3 July'),
            Signal(1, 2, 'Sold', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'Tell a program what to do next. "Change this" and "send it again later" need two different answers.',
  limit:
      'It helps only when a reply arrives. If the reply is lost, the hotel cannot know whether the ticket was sold, so its next try needs a key that you recognise.',
  alternative:
      'If a person fills in a form on your own site, a clear sentence beside the wrong field helps more than any status number.',
  why: [
    Explanation(
      'Why 422 and not 400?',
      '400 would be fair too, and many APIs use it for a bad date. 422 is a little more exact: the order could be read and still not carried out. What matters is that it differs from 503. Pick one, write it down and keep it.',
    ),
    Explanation(
      'Is a 4xx always final?',
      'No. 429 says "too many requests" and may name a time to wait. The same request can work a minute later. List the exceptions for your callers.',
    ),
    Explanation(
      'Is it safe to send again after every 5xx?',
      'Only if a repeat does no harm. The server may have sold the ticket before it failed. HTTP itself tells programs not to repeat a request like an order by themselves unless they know it is safe.',
    ),
    Explanation(
      'Why not keep 200 and add "success: false"?',
      'Hotels could learn to read it. Monitoring and shared libraries usually look at the status, so your failures would be counted as sales that went well.',
    ),
  ],
  twist: Scene(
    id: 'full-became-no-places-left',
    story:
        'If a tour is full, one English hotel\'s site offers the guest another time. It knows by looking for the word "full" in your refusal. On Monday you reword it to "No places left". The offers stop, and guests see an error.',
    facts: [
      'You have 14 reasons for refusing an order.',
      "Hotels also show your sentence to guests. You write it in the guest's language, one of five.",
    ],
    question: 'What should hotels look at to know the reason?',
    choices: [
      Choice(
        'sentences-set-in-stone',
        'The same sentences, which you promise never to change again.',
        verdict: Verdict.costs,
        result: 'It works, with 70 sentences you may not touch.',
        because:
            '14 reasons in five languages make 70. A spelling mistake in one of them now has to stay, because some hotel may be matching it.',
      ),
      Choice(
        'number-for-each-reason',
        'The status number, with a different one for each of the 14 reasons.',
        verdict: Verdict.costs,
        result: 'Hotels cope. You invent most of the numbers.',
        because:
            'HTTP has no number for "tour is full". Software that meets an unknown 471 must treat it as a plain 400, so only the hotels you told know what it means.',
      ),
      Choice(
        'fixed-word-beside-it',
        'A short fixed word sent beside the sentence, such as "tour-full".',
        verdict: Verdict.fits,
        result: 'You reword, and the offers keep coming.',
        because:
            'Programs read the fixed word, and guests read the sentence. You can reword it without asking a single hotel. RFC 9457 describes a standard form for such errors.',
        picture: Holders('One refusal, two readers', [
          Holder('For the program', [
            'Status 422',
            'Reason: tour-full',
          ], tone: Tone.good),
          Holder('For the guest', ['"No places left on this tour"']),
        ]),
      ),
      Choice(
        'english-copy-of-sentence',
        'The sentence in English, which you now add to every refusal.',
        verdict: Verdict.breaks,
        result: 'The offers stop again.',
        because:
            'A hotel no longer has to match five languages. It still matches a sentence, and to the person who edits it, a sentence is only text.',
        onlyIf: 'someone rewords the English sentence',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'thirty-dishes-disappear',
      story:
          'At half-time, 30 dishes disappear from the tills of a stadium. The stock service had lost its database for a minute. Each till asked about its dishes, heard "404 Not Found", and took them off the screen, as it does for dishes that are no longer sold.',
      facts: [
        'Putting a dish back takes a manager and two minutes.',
        'The stock service itself kept running.',
        'Pies can sell out within a minute.',
      ],
      question: 'What should the service answer when it cannot look?',
      choices: [
        Choice(
          'zero-in-stock',
          'Status 200 and "0 left", so that no dish is taken off.',
          verdict: Verdict.breaks,
          result: '30 dishes show as sold out.',
          because:
              'The dishes stay on the screen and nobody can order them. The warming cabinets are full of pies.',
        ),
        Choice(
          'not-found-ask-twice',
          'Status 404 as now. Tills wait two minutes and ask again before removing.',
          verdict: Verdict.costs,
          result: 'A one minute fault does no harm.',
          because:
              'A fault longer than two minutes empties the screens again. The till still cannot tell "no such dish" from "I cannot look", so it only decides later.',
        ),
        Choice(
          'cannot-say-now',
          'Status 503, until it can reach its database again.',
          verdict: Verdict.fits,
          result: 'The tills learn nothing and change nothing.',
          because:
              'A till removes a dish only when told that it does not exist. It keeps this one, and can show the seller that its count may be old.',
        ),
        Choice(
          'last-count-as-fresh',
          'Status 200 and the last count it remembers for that dish.',
          verdict: Verdict.costs,
          result: 'No dish disappears. Sellers trust an old count.',
          because:
              'The reply looks like any other, so the till cannot warn anyone. If the pies ran out a moment ago, a fan pays for one that is gone.',
        ),
      ],
    ),
    Scene(
      id: 'lorry-with-two-ferries',
      story:
          'A moving company\'s program books a ferry for each lorry through your API. Your server saves one booking, fails to send the confirmation email, and answers 500. The program sends the request again. The lorry is now booked twice, and both bookings are paid for.',
      facts: [
        'Programs send again after a server error (5xx). After a refusal (4xx) they stop and alert a person.',
        'The email can go out an hour late without harm.',
      ],
      question: 'What should your server answer when only the email fails?',
      choices: [
        Choice(
          'four-two-two-to-stop',
          '422, so that the program does not send it again.',
          verdict: Verdict.breaks,
          result: 'One booking, reported as refused.',
          because:
              'The program tells a person that the booking failed. That person books with another ferry company, and the lorry has two bookings again.',
          onlyIf: 'the person books elsewhere without checking with you',
        ),
        Choice(
          'cancel-then-five-hundred',
          '500, after cancelling the booking that was just saved.',
          verdict: Verdict.costs,
          result: 'One booking, once the email works again.',
          because:
              'Each try books, fails to send the email and cancels. A good booking is thrown away every time, and someone else can take the space in between.',
        ),
        Choice(
          'booked-email-later',
          'Success, with the booking number and "email to follow".',
          verdict: Verdict.fits,
          result: 'One booking, and an email a little later.',
          because:
              'The program asked for a booking and there is one. The answer reports that, and the server keeps trying the email by itself.',
        ),
        Choice(
          'five-hundred-explained',
          '500, with "The ferry is booked, only the email failed" in the text.',
          verdict: Verdict.breaks,
          result: 'Booked twice again.',
          because:
              'The program looks at the status, sees a 5xx and sends the request again. The explanation is written for a reader who is not there.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 9110: HTTP status codes',
      'https://www.rfc-editor.org/rfc/rfc9110.html#name-status-codes',
    ),
    Source(
      'RFC 9457: problem details for HTTP APIs',
      'https://www.rfc-editor.org/rfc/rfc9457.html',
    ),
    Source(
      'RFC 6585: too many requests',
      'https://www.rfc-editor.org/rfc/rfc6585.html#section-4',
    ),
  ],
);

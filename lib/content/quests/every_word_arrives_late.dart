import '../concepts/interview_fundamentals.dart';
import '../concepts/networking.dart';
import '../picture.dart';
import '../quest.dart';

const _actors = ['Interview', 'Interpreter'];

const everyWordArrivesLate = Quest(
  title: 'The interpreter keeps falling behind',
  domain: Domain.realTime,
  level: 2,
  concept: tcpVsUdp,
  related: [headOfLineBlocking, latencyVsThroughput],
  scene: Scene(
    id: 'every-word-arrives-late',
    story:
        'A sign language interpreter works from a farmhouse with a weak mobile link. Your app brings her the sound of a job interview, and she signs it on video for a deaf candidate. The sound keeps stopping, then a rush of old words arrives.',
    facts: [
      'The app sends the sound over TCP, in pieces of 20 ms.',
      'About 1 piece in 100 is lost. A round trip takes 250 ms.',
      'She can guess 20 ms of sound, but not a whole word.',
      'The later the sound reaches her, the more people talk over each other.',
    ],
    question: 'How should the app send and play the sound?',
    choices: [
      Choice(
        'two-second-buffer',
        'Keep TCP, and hold two seconds of sound before playing it.',
        verdict: Verdict.breaks,
        result: 'Smooth sound, two seconds behind.',
        because:
            'The stops are hidden. But every question reaches the candidate two seconds late, and the interviewer fills each silence by talking again.',
      ),
      Choice(
        'jump-to-newest',
        'Keep TCP, and jump to the newest sound after each stop.',
        verdict: Verdict.breaks,
        result: 'About one word goes missing every two seconds.',
        because:
            'TCP holds back the next 15 pieces while it sends the lost one again. Jumping ahead throws them away, so one lost piece costs 300 ms of speech.',
        picture: Messages(
          'Piece 8 is lost on the way, with TCP',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Piece 7'),
            Signal.lost(0, 1, 'Piece 8'),
            Signal(0, 1, 'Pieces 9 to 23'),
            Signal.note(1, 'Silent, waiting for 8', tone: Tone.bad),
            Signal(0, 1, 'Piece 8 again, 300 ms late'),
            Signal.note(1, 'Drops 8 to 22, plays 23', tone: Tone.bad),
          ],
        ),
      ),
      Choice(
        'ask-for-lost-pieces',
        'Move to UDP, hold 300 ms of sound, and ask again for lost pieces.',
        verdict: Verdict.costs,
        result: 'Nearly whole sound, with every word 300 ms later.',
        because:
            'A second copy usually comes before its turn to play. Every question and answer is delayed to rescue pieces she could have guessed.',
      ),
      Choice(
        'play-past-the-gap',
        'Move to UDP, hold 40 ms of sound, and skip pieces that are lost.',
        verdict: Verdict.fits,
        result: 'Tiny gaps, and she keeps up.',
        because:
            'Piece 9 plays on time although 8 never came, and the app covers the 20 ms hole with a guess. Holding 40 ms is enough to even out pieces that arrive unevenly.',
        picture: Messages(
          'The same loss, with UDP',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Piece 7'),
            Signal.lost(0, 1, 'Piece 8'),
            Signal(0, 1, 'Piece 9'),
            Signal.note(1, 'Guesses 20 ms, plays 9', tone: Tone.good),
            Signal(0, 1, 'Piece 10'),
            Signal.note(1, 'Plays 10 on time', tone: Tone.good),
          ],
        ),
      ),
    ],
  ),
  takeaway:
      'When late data is worthless, do not wait for it. Send it over UDP and carry on past what is lost.',
  limit:
      'Guessing covers a short hole. When many pieces in a row are lost, words go missing. UDP also keeps sending into a full link unless your app slows down.',
  alternative:
      'With a 20 ms round trip, asking again for lost pieces would add almost no delay. She would then hear nearly everything.',
  why: [
    Explanation(
      'Why does one lost piece stop the others?',
      'TCP hands data to the app in the order it was sent. Piece 9 is already on her computer, but the app cannot have it before piece 8. Noticing the loss takes about 60 ms, and sending it again takes a 250 ms round trip.',
    ),
    Explanation(
      'What does she hear in the hole?',
      'The voice decoder makes up 20 ms from the sound just before it. Opus, a common voice format, allows for this in its standard. The longer the hole, the worse the guess.',
    ),
    Explanation(
      'Do I have to build this myself?',
      'Usually not. WebRTC, which is built into browsers, sends voice over UDP with encryption and a small buffer for uneven arrival. If a network blocks UDP, it can go over TCP through a relay that you run, and then the stops can return.',
    ),
  ],
  twist: Scene(
    id: 'storm-over-the-farmhouse',
    story:
        'You move to UDP. Then a storm weakens the farmhouse signal. Now 1 piece in 12 is lost, about four every second. With so many guesses, the ends of words blur and she misses them.',
    facts: [
      'Almost every hole is a single piece.',
      'The sound fills two thirds of what the link can carry.',
      'A round trip still takes 250 ms, and people still talk over each other when the sound lags.',
    ],
    question: 'How do you get the word endings back?',
    choices: [
      Choice(
        'every-piece-twice',
        'Send every piece twice, one right after the other.',
        verdict: Verdict.breaks,
        result: 'The link overflows, and more pieces are lost.',
        because:
            'Two copies of two thirds make four thirds. That is a third more than the link can carry.',
      ),
      Choice(
        'rough-copy-of-previous',
        'Put a rough copy of the previous piece inside each piece.',
        verdict: Verdict.fits,
        result: 'Most holes are filled, for 20 ms more delay.',
        because:
            'When 8 is lost, 9 carries a rough version of it. If each copy is a third of a piece, the link is eight ninths full.',
        picture: Messages(
          'Each piece also carries the one before',
          actors: _actors,
          signals: [
            Signal(0, 1, 'Piece 7, rough 6'),
            Signal.lost(0, 1, 'Piece 8, rough 7'),
            Signal(0, 1, 'Piece 9, rough 8'),
            Signal.note(1, 'Plays rough 8, then 9', tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'hold-and-ask-again',
        'Hold 300 ms of sound, and ask again for each lost piece.',
        verdict: Verdict.costs,
        result: 'Clear endings, with every word 300 ms later.',
        because:
            'About 1 piece in 150 is now lost twice, which she can live with. She is further behind the room in every sentence.',
      ),
      Choice(
        'halve-sound-quality',
        'Send the sound at half the quality.',
        verdict: Verdict.breaks,
        result: 'Worse sound with the same holes.',
        because:
            'The pieces are lost to a weak signal, and the link already has room to spare. Smaller pieces still get lost.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'courtroom-recording-clicks',
      story:
          'A court streams each hearing over UDP, from a box beside the judge to a storage server. When a lawyer orders a recording, it has clicks and clipped words.',
      facts: [
        'Nobody listens while the hearing is on.',
        'The box has room for a day of sound.',
        'The network loses about 1 packet in 500.',
      ],
      question: 'How should the sound reach the server?',
      choices: [
        Choice(
          'smooth-the-gaps',
          'Over UDP, with the server filling each hole from the sound around it.',
          verdict: Verdict.breaks,
          result: 'The clicks go. The clipped words stay clipped.',
          because: 'The filled part is a guess. A court needs what was said.',
        ),
        Choice(
          'tcp-from-kept-copy',
          'Over TCP, kept on the box until the server confirms it.',
          verdict: Verdict.fits,
          result: 'Whole recordings, sometimes a few seconds later.',
          because:
              'TCP sends lost packets again. The wait costs nothing here, and if the cable is cut the box still has the sound.',
        ),
        Choice(
          'packet-pairs',
          'Over UDP, with each packet sent twice in a row.',
          verdict: Verdict.breaks,
          result: 'Fewer holes, but still some.',
          because:
              'Two packets sent together are easily lost together. When that happens, nothing asks for them again.',
          onlyIf: 'both copies of a packet are lost',
        ),
        Choice(
          'memory-card-each-evening',
          'On a memory card that a clerk carries over each evening.',
          verdict: Verdict.costs,
          result: 'Whole recordings, a day late and by hand.',
          because:
              'The box records without a network, so nothing is lost on the way. Somebody has to visit every courtroom each evening.',
        ),
      ],
    ),
    Scene(
      id: 'player-piano-stuck-note',
      story:
          "A teacher in Oslo plays, and a pupil's piano in Lima moves its own keys to match. Each press and each release goes once, over UDP. Now and then a note sounds on long after she let go.",
      facts: [
        'About 1 packet in 50 is lost. A round trip takes 200 ms.',
        'A key that moves over 150 ms late ruins the rhythm.',
        'She holds some notes for five seconds.',
      ],
      question: 'How should the key movements travel?',
      choices: [
        Choice(
          'tcp-for-keys',
          'Over TCP, so that every release arrives.',
          verdict: Verdict.breaks,
          result: 'No stuck notes. The music stumbles instead.',
          because:
              'A lost packet is sent again after a round trip at the earliest, so it arrives 200 ms late or more. Every note behind it waits too.',
        ),
        Choice(
          'lift-after-two-seconds',
          'As now, but the piano lifts any key after two seconds.',
          verdict: Verdict.breaks,
          result: 'Five-second notes are cut to two.',
          because:
              'The piano cannot tell a lost release from a note she is holding. Real stuck notes still sound for two seconds.',
        ),
        Choice(
          'confirm-each-movement',
          'Over UDP, with the piano confirming each movement or getting it again.',
          verdict: Verdict.costs,
          result: 'Stuck notes end about 200 ms late.',
          because:
              'Her side learns of a loss only after a round trip. A press that is sent again comes too late to play, so your code must drop it.',
        ),
        Choice(
          'all-keys-every-20-ms',
          'Over UDP, a list of all keys now down, 50 times a second.',
          verdict: Verdict.fits,
          result: 'A lost release is put right 20 ms later.',
          because:
              'The next list leaves that key out, so no single packet matters. Number the lists and ignore old ones. Even with the loudness of each key, a list is tiny.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'RFC 9293: TCP delivers bytes in order',
      'https://www.rfc-editor.org/rfc/rfc9293.html',
    ),
    Source(
      'RFC 8085: what an app must do itself over UDP',
      'https://www.rfc-editor.org/rfc/rfc8085.html',
    ),
    Source(
      'RFC 6716: how Opus covers lost packets',
      'https://www.rfc-editor.org/rfc/rfc6716.html',
    ),
  ],
);

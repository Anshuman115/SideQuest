import '../../content/quest.dart';
import '../brief.dart';

const homeworkRunner = Brief(
  id: 'homework-runner',
  title: 'Homework runner',
  look: Domain.security,
  story:
      "It is 23:40 and homework is due at midnight. Amina uploads a program that plans train routes and waits for her mark. In the same minute, a classmate uploads one that never stops, and another uploads one that goes looking for the teacher's answers.",
  facts: [
    'In the last hour before midnight, 30,000 students each hand in 3 times.',
    'Each program runs against 20 tests. A test usually takes 1 second on one processor core, and is stopped after 5.',
    'On a normal evening the mark should be there within a minute.',
    "A student's code must never reach other students' work, the marks or the expected answers.",
  ],
  tasks: {
    Part.needs: Task(
      'What do students and teachers need from it, and what will you leave out?',
      [
        Point(
          'Hand in a program, have it run against the tests, and get a mark.',
          'The teacher sets the tests once. Nobody has to read 30,000 programs by hand.',
        ),
        Point(
          'Says which moment counts as handed in.',
          'She uploads at 23:58 and it runs at 00:04. If the time of running counts, the queue made her late.',
        ),
        Point(
          'Says how much a student sees about a test that failed.',
          'If you show every expected answer, a program can print them all next time. If you show nothing, Amina cannot find her mistake.',
        ),
        Point(
          'Leaves something out on purpose, such as finding copied work or comments from teachers.',
          'Comparing every program with every other is a different job, and it can wait until after midnight.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many programs a second, how many processor cores, and what does the last rush do?',
      [
        Point(
          'About 25 programs a second in the last hour.',
          '30,000 students times 3 is 90,000. Divided by 3,600 seconds that is 25.',
        ),
        Point(
          'About 500 cores busy all the time in that hour.',
          'Each program needs 20 tests of 1 second. 25 a second times 20 seconds is 500.',
        ),
        Point(
          'Decides whether to size for the final minutes or let people wait.',
          'If half of them come in the last 10 minutes, that is 75 a second and 1,500 cores. Those are idle on most other evenings.',
        ),
      ],
    ),
    Part.design: Task("Follow Amina's program from her upload to her mark.", [
      Point(
        'Saves the program and its time, and confirms that, before running it.',
        'At 23:58 she needs to know that it is handed in. The mark can come later.',
      ),
      Point(
        'Programs wait in line when all machines are busy.',
        'If 75 arrive a second and you can finish 25, starting them all at once slows every one. Correct programs could then run out of time.',
      ),
      Point(
        "Decides the mark outside the place where the student's code runs.",
        'The code gets a question and gives back an answer. If the expected answer or the mark is in the same place, it can read one or write the other.',
      ),
      Point(
        'A correct program gets the same mark on a busy evening as on a quiet one.',
        'If two programs share a core, a 3 second test can take 6 and be stopped. A whole core for each helps, and so does counting the processor time it used.',
      ),
    ]),
    Part.hardPart: Task(
      "One program never stops, one fills the disk, one looks for the answers. How do you run strangers' code?",
      [
        Point(
          'Limits time, memory, disk and the number of processes from outside the program.',
          'The program will not stop itself, and it may have started others. All of them have to end when the 5 seconds are over.',
        ),
        Point(
          'Gives the program no network, or only what the homework needs.',
          'With one, it can send the tests to a friend, or attack other computers from your address.',
        ),
        Point(
          'Every run starts clean, and nothing it leaves behind reaches the next one.',
          "If a file stays on the disk, the next student's program can read Amina's work from it.",
        ),
        Point(
          'Says what the code could reach if it broke out, and keeps that small.',
          'Sandboxes and even virtual machines have had holes. A second layer helps, and so does a machine that holds no marks, answers or passwords.',
        ),
      ],
    ),
    Part.failure: Task(
      'At 23:50, half of the machines that run programs stop. What do students see?',
      [
        Point(
          'Handing in still works, and the time still counts.',
          'Saving a file does not need the machines that run it. Otherwise your outage makes people late who had finished in time.',
        ),
        Point(
          'A program that was cut off is run again, and is not marked as failed.',
          'She sees "still waiting" for a while. A zero because your machine died is a wrong mark.',
        ),
        Point(
          'Tells students that they are waiting, and roughly how long.',
          'With 250 of 500 cores you finish 12.5 a second while 25 arrive. By midnight 7,500 are waiting. People who see nothing hand in again.',
        ),
      ],
    ),
  },
);

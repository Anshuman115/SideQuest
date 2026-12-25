import '../../content/quest.dart';
import '../brief.dart';

const rideMatching = Brief(
  id: 'ride-matching',
  title: 'Ride matching',
  look: Domain.realTime,
  story:
      'Arjun stands outside a station in the rain and taps to book. A driver two streets away gets the offer and accepts. Arjun watches the car move closer on his map.',
  facts: [
    '200,000 drivers are online at the busiest time. Each sends its location every 4 seconds.',
    '2 million rides a day. The busiest time sees 5 times the average.',
    'Finding nearby drivers should take under 2 seconds. A driver has 15 seconds to accept an offer.',
    'A driver must never be given two rides at once.',
  ],
  tasks: {
    Part.needs: Task(
      'What must happen between the tap and the pickup, and what will you leave out?',
      [
        Point(
          'A rider asks, one driver accepts, and the rider sees the car approach.',
          'This is the whole promise. Ratings, receipts and history can come later.',
        ),
        Point(
          'Says what happens when a driver declines or does not answer.',
          'Drivers are busy driving. Silence is common, and the rider cannot wait forever on one person.',
        ),
        Point(
          'Says what the rider sees when no driver is free nearby.',
          'A spinner that never ends is worse than an honest no or an expected wait.',
        ),
        Point(
          'Leaves something out on purpose, such as payments, shared rides or bookings ahead.',
          'Each one changes how matching works. Say which ones the first version skips.',
        ),
      ],
    ),
    Part.numbers: Task(
      'How many location updates and ride requests a second, and how much live data?',
      [
        Point(
          'About 50,000 location updates a second at the busiest time.',
          '200,000 drivers, each reporting once every 4 seconds.',
        ),
        Point(
          'About 23 ride requests a second on average, about 115 at peak.',
          '2 million divided by 86,400 is 23. Five times that is about 115.',
        ),
        Point(
          'Sees that location updates far outnumber ride requests.',
          '50,000 against 115 is over 400 to 1. Most of the traffic never turns into a ride.',
        ),
        Point(
          'Latest locations of all drivers are small enough to hold in memory.',
          'If one location takes 100 bytes, 200,000 drivers need 20 MB. The trouble is how fast it changes, not its size.',
        ),
      ],
    ),
    Part.design: Task(
      "Follow one ride request from the rider's tap to a driver accepting it.",
      [
        Point(
          "Keeps each driver's latest location somewhere that handles constant overwrites cheaply.",
          '50,000 writes a second, each stale 4 seconds later. A durable row update for every one is mostly wasted work.',
        ),
        Point(
          'Finds nearby drivers without checking every driver.',
          'Measuring all 200,000 for each of 115 requests is 23 million distance checks a second.',
        ),
        Point(
          'Chooses among nearby drivers, knowing the closest may not arrive soonest.',
          'A driver 200 meters away across a river can be ten minutes out.',
        ),
        Point(
          'Saves the ride and its current state so a crash does not lose it.',
          'Requested, accepted, picked up, finished. Both phones must agree which one is true.',
        ),
      ],
    ),
    Part.hardPart: Task(
      'Two riders side by side tap at once while drivers keep moving. Who gets whom?',
      [
        Point(
          'Claiming a driver is one indivisible step, so only one ride wins.',
          'Two matchers can both read the driver as free. If reading and writing are separate, both succeed.',
        ),
        Point(
          'An offer ends after a set time, and ignoring it does not leave anyone stuck.',
          'After 15 seconds the ride can go to someone else. A driver who was set aside for it becomes free again.',
        ),
        Point(
          'A late accept for an expired offer is refused and the driver told.',
          'The driver taps at second 16, after the ride went elsewhere. Two drivers must not head to one rider.',
        ),
        Point(
          'Copes with locations that are a few seconds old or missing.',
          'At 40 km an hour a car moves 44 meters in 4 seconds. Drivers who stop reporting should drop out of the search.',
        ),
      ],
    ),
    Part.failure: Task(
      'The store of driver locations restarts empty. What do riders and drivers see?',
      [
        Point(
          "Locations fill back in within seconds from the drivers' regular updates.",
          'Every connected driver reports within 4 seconds, so there is nothing to restore from backup.',
        ),
        Point(
          'Rides already in progress carry on.',
          'This holds if trip state is kept apart from live locations. The car may freeze on the map for a few seconds, but the ride stands.',
        ),
        Point(
          'Keeps searching for a moment instead of telling riders nobody is free.',
          'An empty store looks like an empty city. A false "no drivers" makes Arjun give up and walk.',
        ),
        Point(
          'Says how you would notice that matching has stopped working.',
          'Watch how many requests find no driver, area by area. One town can fail while the total looks fine.',
        ),
      ],
    ),
  },
);

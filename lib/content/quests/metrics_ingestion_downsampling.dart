import '../concepts/reliability.dart';
import '../concepts/storage.dart';
import '../picture.dart';
import '../quest.dart';

const metricsIngestionDownsampling = Quest(
  title: 'The metrics disk is filling up',
  domain: Domain.queues,
  level: 3,
  concept: timeSeriesDownsampling,
  related: [tailLatency],
  scene: Scene(
    id: 'metrics-ingestion-downsampling',
    story:
        'The disk holding your metrics will be full in three weeks. Before every festival sale, the team looks up how slow checkout got during last year\'s sale.',
    facts: [
      'Every 15 seconds, servers report request counts by speed: under 100 ms, 250 ms, and so on.',
      'Incident reviews need 15-second detail, but only for two weeks.',
      'For a year, you need each hour\'s p99, the time 99% of requests beat.',
    ],
    question: 'What should you keep of old data?',
    choices: [
      Choice(
        'add-summaries-keep-raw',
        'Add hourly summaries, and keep the 15-second points as well.',
        verdict: Verdict.breaks,
        result: 'The disk fills even sooner.',
        because:
            'Summaries are extra data. No space comes back until old points are deleted.',
      ),
      Choice(
        'hourly-average-of-p99',
        'Work out a p99 every 15 seconds, keep each hour\'s average of them, and delete points after two weeks.',
        verdict: Verdict.breaks,
        result: 'Last year\'s slow hours read wrong.',
        because:
            'Every 15 seconds counts the same in that average, whether it held 5 requests or 5,000.',
        onlyIf: 'traffic and speed change during the hour',
        picture: Bars(
          '995 requests at 100 ms. Then 5 at 2,000 ms.',
          unit: 'ms',
          bars: [
            Bar.amount('Busy 15 seconds, p99', 100),
            Bar.amount('Quiet 15 seconds, p99', 2000),
            Bar.amount('Average of the two', 1050, tone: Tone.bad),
            Bar.amount('True p99 of all 1,000', 100, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'hourly-bucket-counts',
        'Add up each hour\'s counts by speed, then delete points after two weeks.',
        verdict: Verdict.fits,
        result: 'Space comes back, and old p99 still works.',
        because:
            'Counts add up exactly. An hour\'s p99 comes from all its requests, as precisely as the speed bands allow.',
        picture: Bars(
          'Points kept for one series over a year',
          unit: 'points',
          bars: [
            Bar.amount('Every 15 seconds, all year', 2102400, tone: Tone.bad),
            Bar.amount('Two weeks full, then hourly', 89064, tone: Tone.good),
          ],
        ),
      ),
      Choice(
        'collect-every-five-minutes',
        'Collect every five minutes instead, and keep all of it.',
        verdict: Verdict.breaks,
        result: 'Short stalls blur into five-minute totals.',
        because:
            'It cuts the data twenty times over, but today\'s incidents lose the 15-second detail they need.',
      ),
    ],
  ),
  takeaway:
      'Summarize old data in a form that still adds up, then delete the detail.',
  limit:
      'Once the 15-second points are gone, an old incident can only be studied hour by hour.',
  alternative:
      'If storage is cheap and people often zoom into old days, keep the detail and add summaries to make long graphs quick.',
  why: [
    Explanation(
      'Why can you not average p99s?',
      'A p99 does not say how many requests it stands for. A quiet 15 seconds with 5 slow requests pulls as hard as a busy one with 995 fast ones.',
    ),
    Explanation(
      'What exactly is kept for each hour?',
      'One count for each speed band: how many requests took under 100 ms, how many under 250 ms, and so on. Add the counts of any hours together, and you can read a p99 for that whole time.',
    ),
    Explanation(
      'Do summarizing tools delete the detail for you?',
      'Not always. Thanos, a long-term store for Prometheus, writes summaries beside the raw data, and its documentation says this saves no space. You set how long each is kept.',
    ),
  ],
  twist: Scene(
    id: 'raw-deleted-before-summary',
    story:
        'Your tool now writes the summaries. To free the most disk, a teammate wants to delete 15-second data after one day.',
    facts: [
      'The tool summarizes data only once it is 40 hours old.',
      'The team now agrees that one day of full detail is enough.',
    ],
    question: 'How long should the 15-second data be kept?',
    choices: [
      Choice(
        'raw-one-day',
        'One day.',
        verdict: Verdict.breaks,
        result: 'No summaries. Data vanishes after a day.',
        because:
            'The points are deleted at 24 hours. At 40 hours there is nothing left to summarize.',
        picture: Bars(
          'Age of the data, in hours',
          unit: 'h',
          bars: [Bar.amount('Raw data is deleted', 24, tone: Tone.bad)],
          limit: Limit('Summary would be made', 40),
        ),
      ),
      Choice(
        'raw-three-days',
        'Three days.',
        verdict: Verdict.fits,
        result: 'Every hour gets summarized, then freed.',
        because:
            'The detail outlives the 40 hours with time to spare if the summarizing job runs late.',
      ),
      Choice(
        'raw-two-weeks',
        'Two weeks.',
        verdict: Verdict.costs,
        result: 'Summaries work, on much more disk than needed.',
        because:
            'You hold eleven more days of 15-second points than with three days, on a disk that is already short of room.',
      ),
    ],
  ),
  reviews: [
    Scene(
      id: 'soil-frost-history',
      story:
          'A farm records soil temperature every 10 seconds, and the little logger is full. Next spring the farmer wants to know which days had a frost.',
      facts: [
        'A frost is any dip below 0°C, even for a few minutes.',
        'She also compares each day\'s average between years.',
        'She needs every reading for one week only.',
      ],
      question: 'What should be kept for each old day?',
      choices: [
        Choice(
          'daily-average-temperature',
          'The day\'s average temperature, from all its readings.',
          verdict: Verdict.breaks,
          result: 'A short night frost disappears.',
          because:
              'One number for the whole day cannot show how low it got at 4 am.',
          onlyIf:
              'the rest of the day is warm enough to lift the average above zero',
        ),
        Choice(
          'hourly-average-temperature',
          'An average temperature for each of its 24 hours.',
          verdict: Verdict.breaks,
          result: 'A brief dip below zero can vanish.',
          because:
              'Ten minutes at minus 1 and fifty at plus 1 average out above zero.',
          onlyIf: 'the frost lasts only part of an hour',
        ),
        Choice(
          'low-high-total-count',
          'Its lowest, highest, total and number of readings.',
          verdict: Verdict.fits,
          result: 'Every frost and every average survives.',
          because:
              'The lowest reading shows any dip. Total divided by number gives the exact average.',
        ),
      ],
    ),
    Scene(
      id: 'bus-ride-time-report',
      story:
          'A bus company\'s report says a ride took 34 minutes on average last month. Adding up the trip records gives 26.',
      facts: [
        'Each hour keeps one number, its average ride time.',
        'Trip records must be deleted after a month, because they name riders.',
        'A night hour has 5 trips, on long routes. A rush hour has 900.',
        'The report must give the average over all trips.',
      ],
      question: 'What should each hour\'s summary hold?',
      choices: [
        Choice(
          'hour-average-and-median',
          'The hour\'s average, and its middle ride time.',
          verdict: Verdict.breaks,
          result: 'The monthly figure is still too high.',
          because:
              'Neither number says how many trips it came from, so 5 night trips still weigh as much as 900.',
        ),
        Choice(
          'keep-every-trip',
          'Stop summarizing, and keep every trip record.',
          verdict: Verdict.breaks,
          result: 'A true average, and riders\' names kept too long.',
          because:
              'It gets the number right, but every record names a rider and had to be gone after a month.',
        ),
        Choice(
          'hour-minutes-and-trips',
          'The total minutes ridden, and the number of trips.',
          verdict: Verdict.fits,
          result: 'The monthly figure is right.',
          because:
              'Add all the minutes, add all the trips, then divide once. Busy hours count for as many trips as they had.',
        ),
      ],
    ),
  ],
  sources: [
    Source(
      'Thanos: downsampling, resolution and retention',
      'https://thanos.io/tip/components/compact.md/',
    ),
    Source(
      'Prometheus: why precomputed percentiles cannot be averaged',
      'https://prometheus.io/docs/practices/histograms/',
    ),
  ],
);

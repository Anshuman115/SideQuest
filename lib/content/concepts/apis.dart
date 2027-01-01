import '../concept.dart';

const asynchronousJobs = Concept(
  id: 'asynchronous-request',
  name: 'Asynchronous request',
  summary:
      'The server accepts slow work, answers at once with a job number, and delivers the result later.',
  how:
      'You send in a video to convert and get job 812 back within a second. A worker does the converting. You ask about job 812 now and then until the video is there. HTTP status 202 means accepted, and the job can still fail.',
  avoid:
      'It does not make the work faster. Every caller must now handle jobs that wait, fail or expire, and results must be stored until someone collects them.',
);

const backendForFrontend = Concept(
  id: 'backend-for-frontend',
  name: 'Backend for frontend',
  summary:
      "A small server made for one app, which gathers and trims what that app's screens need.",
  how:
      "A bank has a phone app and a website for its branches. The phone's own backend calls accounts, cards and offers, and returns one short reply for the first screen. The website has another backend, which returns longer replies for bigger screens.",
  avoid:
      'Each backend is one more thing to release and watch. It saves little when a screen already needs a single small reply.',
);

const partialSuccess = Concept(
  id: 'partial-success',
  name: 'Partial success',
  summary:
      'Each item in a batch request can succeed or fail alone, and the reply says which did.',
  how:
      'A phone sends 10 text messages in one request. Nine are accepted, and one has a bad number. The reply lists a result for each message by its ID, so the phone knows which one to fix. Amazon SQS answers batch sends this way.',
  avoid:
      'Callers that check only the overall status will miss failures. Both sides have more outcomes to handle and test than with a plain yes or no.',
);

const errorContract = Concept(
  id: 'error-contract',
  name: 'Error contract',
  summary:
      'An agreed form for failures, so a program can tell what went wrong and what to do next.',
  how:
      'A parking service lists its failures, and what to do about each. An expired card gets a status from 400 to 499, so the app asks for another card. A database fault gets one from 500 to 599, so the app waits and tries again.',
  avoid:
      'It cannot help when no reply arrives. Do not put passwords, database queries or stack traces in an error that outsiders can read.',
);

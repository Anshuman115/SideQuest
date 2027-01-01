import '../concept.dart';

const secretRotation = Concept(
  id: 'secret-rotation',
  name: 'Secret rotation',
  summary:
      'Replace a key or password with a new one and cancel the old, so every copy of the old one stops working.',
  how:
      'Once a year a parking firm changes its email provider key, though nothing has leaked. It creates key B, gives it to both servers, waits until the provider shows key A unused, then cancels A. No email is lost on the way.',
  avoid:
      'It does not undo what the old key was used for. It helps little when the new key goes back to the place that leaked the old one.',
);

const leastPrivilege = Concept(
  id: 'least-privilege',
  name: 'Least privilege',
  summary:
      'Give each person and program only the access its job needs, so a mistake or a stolen login reaches less.',
  how:
      'A library app that prints overdue letters may read names and loans. It cannot delete books or see fines. If its password leaks, the thief gets names and loans, and nothing else.',
  avoid:
      'It does not stop misuse of the access that is left. Cut too close, and people may share passwords to get their work done.',
);

const auditTrail = Concept(
  id: 'audit-trail',
  name: 'Audit trail',
  summary:
      'A dated record of who did what to which item, including who only looked at it.',
  how:
      'A bank teller opens an account page. Before the page appears, a row is saved: teller, account, time. When a customer complains, the bank lists everyone who looked.',
  avoid:
      'It explains what happened and blocks nothing. Keep secrets out of the rows, or the trail becomes one more place they can leak from.',
);

const tenantIsolation = Concept(
  id: 'tenant-isolation',
  name: 'Tenant isolation',
  summary:
      'Keep each customer of a shared service away from the data of the others, even when code has a mistake.',
  how:
      'Forty gyms share one booking service. Each request carries the gym from the login, and the database adds "only this gym" to every query by itself. A query that forgets to ask for one gym still gets one gym.',
  avoid:
      'It does not decide who inside one customer may see what. A trainee at a gym can still read its payroll unless a second rule stops that.',
);

const credentialStuffing = Concept(
  id: 'credential-stuffing',
  name: 'Credential stuffing',
  summary:
      'Trying names and passwords leaked from one site on another, because people use the same password twice.',
  how:
      'A forum loses its passwords. A program tries each pair once at an online grocer, from thousands of addresses. Some of them open. A second proof on new devices stops most of those.',
  avoid:
      'It is different from guessing many passwords on one account. Limits per account stop that kind and hardly notice this one.',
);

const dataMinimization = Concept(
  id: 'data-minimization',
  name: 'Data minimization',
  summary:
      'Collect only what a named purpose needs, and delete it when the purpose ends.',
  how:
      'A car park needs to know if a plate has paid. It stores the plate and an end time, and deletes both the next day. It never stores a photo of the driver, so no thief can take one.',
  avoid:
      'Leave out too much and you cannot find a fault later. Write down the purpose first, then pick the fields.',
);

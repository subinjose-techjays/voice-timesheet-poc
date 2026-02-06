import '../models/job.dart';

List<Job> getMockJobs() {
  return [
    Job(
      serviceOrderNumber: '92560',
      issueTitle: 'Garbage Disposal Not Working',
      address: '1847 Elm St',
      unitNumber: '4',
    ),
    Job(
      serviceOrderNumber: '92561',
      issueTitle: 'Leaky Faucet in Kitchen',
      address: '2301 Oak Ave',
      unitNumber: '12',
    ),
    Job(
      serviceOrderNumber: '92562',
      issueTitle: 'Front Door Won\'t Lock',
      address: '445 Pine Rd',
      unitNumber: '8',
    ),
    Job(
      serviceOrderNumber: '92563',
      issueTitle: 'Toilet Running Constantly',
      address: '892 Maple Dr',
      unitNumber: '2',
    ),
  ];
}

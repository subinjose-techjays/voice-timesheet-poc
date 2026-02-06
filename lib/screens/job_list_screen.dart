import 'package:flutter/material.dart';
import '../models/job.dart';
import '../data/mock_jobs.dart';
import '../widgets/job_card.dart';
import 'voice_input_screen.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({super.key});

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  late List<Job> _jobs;

  @override
  void initState() {
    super.initState();
    _jobs = getMockJobs();
  }

  void _onJobTap(Job job) async {
    final result = await Navigator.push<Job>(
      context,
      MaterialPageRoute(builder: (context) => VoiceInputScreen(job: job)),
    );

    if (result != null && result.isCompleted) {
      setState(() {
        final index = _jobs.indexWhere(
          (j) => j.serviceOrderNumber == result.serviceOrderNumber,
        );
        if (index != -1) {
          _jobs[index] = result;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Jobs'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'Today',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _jobs.length,
          itemBuilder: (context, index) {
            final job = _jobs[index];
            return JobCard(job: job, onTap: () => _onJobTap(job));
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cal_prop/main.dart';
import 'package:cal_prop/models/job.dart';
import 'package:cal_prop/models/parsed_timesheet.dart';
import 'package:cal_prop/models/material_item.dart';
import 'package:cal_prop/widgets/job_card.dart';

void main() {
  group('VoiceTimesheetApp', () {
    testWidgets('App renders job list screen', (WidgetTester tester) async {
      await tester.pumpWidget(const VoiceTimesheetApp());

      // Verify the app bar title
      expect(find.text('My Jobs'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('Job list displays mock jobs', (WidgetTester tester) async {
      await tester.pumpWidget(const VoiceTimesheetApp());

      // Verify mock job data is displayed
      expect(find.text('92560'), findsOneWidget);
      expect(find.text('Garbage Disposal Not Working'), findsOneWidget);
      expect(find.text('1847 Elm St, Unit 4'), findsOneWidget);

      expect(find.text('92561'), findsOneWidget);
      expect(find.text('Leaky Faucet in Kitchen'), findsOneWidget);
    });
  });

  group('Job Model', () {
    test('Job.fromJson creates valid job', () {
      final json = {
        'service_order_number': '12345',
        'issue_title': 'Test Issue',
        'address': '123 Test St',
        'unit_number': '1',
        'is_completed': false,
      };

      final job = Job.fromJson(json);

      expect(job.serviceOrderNumber, '12345');
      expect(job.issueTitle, 'Test Issue');
      expect(job.address, '123 Test St');
      expect(job.unitNumber, '1');
      expect(job.isCompleted, false);
    });

    test('Job.toJson serializes correctly', () {
      final job = Job(
        serviceOrderNumber: '12345',
        issueTitle: 'Test Issue',
        address: '123 Test St',
        unitNumber: '1',
      );

      final json = job.toJson();

      expect(json['service_order_number'], '12345');
      expect(json['issue_title'], 'Test Issue');
      expect(json['address'], '123 Test St');
      expect(json['unit_number'], '1');
      expect(json['is_completed'], false);
    });

    test('Job.fullAddress returns correct format', () {
      final job = Job(
        serviceOrderNumber: '12345',
        issueTitle: 'Test Issue',
        address: '123 Test St',
        unitNumber: '5',
      );

      expect(job.fullAddress, '123 Test St, Unit 5');
    });
  });

  group('ParsedTimesheet Model', () {
    test('ParsedTimesheet.fromJson parses correctly', () {
      final json = {
        'work_description': 'Test work',
        'hours': 2.5,
        'materials': [
          {'item': 'Part A', 'cost': 50.0, 'vendor': 'Store X'},
        ],
      };

      final timesheet = ParsedTimesheet.fromJson(json);

      expect(timesheet.workDescription, 'Test work');
      expect(timesheet.hours, 2.5);
      expect(timesheet.materials.length, 1);
      expect(timesheet.materials[0].item, 'Part A');
    });

    test('ParsedTimesheet.fromJson handles null hours', () {
      final json = {
        'work_description': 'Test work',
        'hours': null,
        'materials': [],
      };

      final timesheet = ParsedTimesheet.fromJson(json);

      expect(timesheet.hours, isNull);
    });

    test('ParsedTimesheet.toJson serializes correctly', () {
      final timesheet = ParsedTimesheet(
        workDescription: 'Test work',
        hours: 3.0,
        materials: [
          MaterialItem(item: 'Part B', cost: 25.0, vendor: 'Store Y'),
        ],
      );

      final json = timesheet.toJson();

      expect(json['work_description'], 'Test work');
      expect(json['hours'], 3.0);
      expect((json['materials'] as List).length, 1);
    });
  });

  group('MaterialItem Model', () {
    test('MaterialItem.fromJson parses correctly', () {
      final json = {
        'item': 'Faucet',
        'cost': 45.99,
        'vendor': 'Hardware Store',
      };

      final material = MaterialItem.fromJson(json);

      expect(material.item, 'Faucet');
      expect(material.cost, 45.99);
      expect(material.vendor, 'Hardware Store');
    });

    test('MaterialItem.fromJson handles null cost and vendor', () {
      final json = {'item': 'Screws', 'cost': null, 'vendor': null};

      final material = MaterialItem.fromJson(json);

      expect(material.item, 'Screws');
      expect(material.cost, isNull);
      expect(material.vendor, isNull);
    });

    test('MaterialItem.toJson serializes correctly', () {
      final material = MaterialItem(
        item: 'Pipe',
        cost: 15.50,
        vendor: 'Plumbing Supply',
      );

      final json = material.toJson();

      expect(json['item'], 'Pipe');
      expect(json['cost'], 15.50);
      expect(json['vendor'], 'Plumbing Supply');
    });
  });

  group('JobCard Widget', () {
    testWidgets('JobCard displays job information', (
      WidgetTester tester,
    ) async {
      final job = Job(
        serviceOrderNumber: '99999',
        issueTitle: 'Widget Test Issue',
        address: '999 Widget St',
        unitNumber: '99',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobCard(job: job, onTap: () {}),
          ),
        ),
      );

      expect(find.text('99999'), findsOneWidget);
      expect(find.text('Widget Test Issue'), findsOneWidget);
      expect(find.text('999 Widget St, Unit 99'), findsOneWidget);
    });

    testWidgets('JobCard shows checkmark when completed', (
      WidgetTester tester,
    ) async {
      final job = Job(
        serviceOrderNumber: '99999',
        issueTitle: 'Completed Issue',
        address: '999 Done St',
        unitNumber: '1',
        isCompleted: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobCard(job: job, onTap: () {}),
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('JobCard onTap is called when tapped', (
      WidgetTester tester,
    ) async {
      bool wasTapped = false;
      final job = Job(
        serviceOrderNumber: '99999',
        issueTitle: 'Tap Test',
        address: '999 Tap St',
        unitNumber: '1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobCard(
              job: job,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(JobCard));
      await tester.pump();

      expect(wasTapped, true);
    });
  });
}

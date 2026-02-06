# Feature: Voice Timesheet POC

## Status
Draft

## Owner
[To be assigned]

## Objective
Replace paper timesheets with a voice-first mobile PWA that allows maintenance technicians to complete job reports by speaking naturally.

**Target Platform:** Progressive Web App (PWA)

**Core Flow:**
1. View list of assigned jobs
2. Select a job → Speak to describe work (with prompt reminders)
3. LLM parses voice into structured fields → Preview and edit → Submit

## Scope

### In Scope
- **Story 1: View Assigned Jobs** - Display job list with SO#, issue, address/unit; card-based layout; completed jobs show checkmark
- **Story 2: Voice Input with Prompt Guidance** - Job context display, prompt reminders, microphone button (64px+), recording indicator, live transcription, Web Speech API
- **Story 3: Preview and Edit Parsed Result** - Show parsed fields (work description, hours, materials), all fields editable, validation, local storage
- PWA requirements (installable on home screen, mobile-first responsive design)
- Local storage for completed jobs (no backend for POC)

### Out of Scope
- Real RMO integration
- QuickBooks sync
- Receipt photo capture and OCR
- GPS location tracking
- Offline voice recording with later sync
- Multi-day job history
- User authentication

## Impacted Files

### New Files
- `lib/models/job.dart` - Job data model
- `lib/models/parsed_timesheet.dart` - Parsed timesheet model
- `lib/models/material.dart` - Material model
- `lib/screens/job_list_screen.dart` - Job list view
- `lib/screens/voice_input_screen.dart` - Voice recording screen
- `lib/screens/preview_edit_screen.dart` - Preview and edit screen
- `lib/services/speech_service.dart` - Web Speech API wrapper
- `lib/services/llm_service.dart` - LLM parsing service
- `lib/services/storage_service.dart` - Local storage service
- `lib/data/mock_jobs.dart` - Mock job data
- `lib/widgets/job_card.dart` - Job card widget
- `lib/widgets/material_item.dart` - Material list item widget

### Modified Files
- `lib/main.dart` - Replace counter app with timesheet app
- `web/manifest.json` - PWA configuration
- `web/index.html` - PWA service worker registration

## Data Model

### Job
```dart
class Job {
  final String serviceOrderNumber;
  final String issueTitle;
  final String address;
  final String unitNumber;
  bool isCompleted;
  ParsedTimesheet? timesheet;
}
```

### ParsedTimesheet
```dart
class ParsedTimesheet {
  String workDescription;
  double? hours;
  List<Material> materials;
}
```

### Material
```dart
class Material {
  String item;
  double? cost;
  String? vendor;
}
```

### Mock Data
| SO# | Issue | Address |
|-----|-------|---------|
| 92560 | Garbage Disposal Not Working | 1847 Elm St, Unit 4 |
| 92561 | Leaky Faucet in Kitchen | 2301 Oak Ave, Unit 12 |
| 92562 | Front Door Won't Lock | 445 Pine Rd, Unit 8 |
| 92563 | Toilet Running Constantly | 892 Maple Dr, Unit 2 |

## LLM Parsing Specification

### Prompt Template
```
You are a property maintenance assistant. Parse this technician's
spoken job description into structured fields.

Extract:
1. work_description: What was done (clean, professional sentences)
2. hours: Time spent (number only, e.g., 2 or 1.5)
3. materials: List of parts/materials with costs if mentioned

Rules:
- Remove filler words (uh, um, like, you know)
- Expand common abbreviations (GD=garbage disposal, WH=water heater, AC=air conditioning, GFCI=GFCI outlet)
- Structure description into clear, professional sentences
- If hours not mentioned, return null
- If no materials mentioned, return empty array
- If cost not mentioned for a material, return null for cost

Return JSON only.
```

## Test Plan

### Unit Tests
- [ ] Job model serialization/deserialization
- [ ] ParsedTimesheet model serialization/deserialization
- [ ] Material model serialization/deserialization
- [ ] LLM response parsing (valid JSON)
- [ ] LLM response parsing (edge cases: missing fields, null values)

### Widget Tests
- [ ] Job list displays all mock jobs
- [ ] Job card shows correct information
- [ ] Completed jobs show checkmark indicator
- [ ] Voice input screen shows job context
- [ ] Voice input screen shows prompt reminders
- [ ] Microphone button has correct tap target size
- [ ] Preview screen shows parsed fields
- [ ] Preview screen fields are editable
- [ ] Submit validation (empty description rejected)
- [ ] Submit validation (zero hours rejected)

### Integration Tests
- [ ] Tap job → navigate to voice input
- [ ] Complete recording → navigate to preview
- [ ] Submit → return to job list with checkmark
- [ ] Re-record returns to voice input

## Rollout

### Phase 1: Job List View
- Create data models
- Create mock data
- Build job list screen with card layout
- Implement navigation

### Phase 2: Voice Input Screen
- Build voice input screen UI
- Implement Web Speech API integration
- Add recording indicator and live transcription
- Handle browser compatibility

### Phase 3: Preview and Edit Screen
- Build preview/edit screen UI
- Implement LLM service for parsing
- Add field editing functionality
- Implement validation
- Add local storage persistence

### Phase 4: PWA Configuration
- Configure manifest.json
- Add service worker
- Test installability
- Mobile-first responsive polish

## Success Metrics (for Demo)
1. Technician can complete a job entry in under 60 seconds
2. Voice transcription is accurate enough to require minimal edits
3. LLM correctly parses hours and materials 90%+ of the time
4. App feels faster and easier than paper to a first-time user

## References
- User Stories: `voice-timesheet-poc-user-stories.md`

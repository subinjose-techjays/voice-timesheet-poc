# Feature: Voice Timesheet POC

## Status
In Progress

## Owner
[To be assigned]

## Objective
Replace paper timesheets with a voice-first mobile PWA that allows maintenance technicians to complete job reports by speaking naturally.

**Target Platform:** Progressive Web App (PWA)

**Core Flow:**
1. View list of assigned jobs
2. Select a job → Speak to describe work (with prompt reminders)
3. LLM parses voice into structured fields → Preview and edit → Submit

---

## User Stories

### Story 1: View Assigned Jobs

**As a** maintenance technician
**I want to** see all jobs assigned to me today
**So that** I can pick one to complete

#### Acceptance Criteria

- [ ] Display list of jobs showing:
  - Service Order number
  - Issue title/summary
  - Property address and unit number
- [ ] Jobs are visually distinct (card-based layout)
- [ ] Tapping a job navigates to the voice input screen
- [ ] Completed jobs show a green checkmark indicator
- [ ] Mock data: 3-4 realistic property maintenance jobs hardcoded

#### Sample Mock Data

| SO# | Issue | Address |
|-----|-------|---------|
| 92560 | Garbage Disposal Not Working | 1847 Elm St, Unit 4 |
| 92561 | Leaky Faucet in Kitchen | 2301 Oak Ave, Unit 12 |
| 92562 | Front Door Won't Lock | 445 Pine Rd, Unit 8 |
| 92563 | Toilet Running Constantly | 892 Maple Dr, Unit 2 |

---

### Story 2: Voice Input with Prompt Guidance

**As a** maintenance technician
**I want to** be reminded what information to include when I speak
**So that** I don't forget to mention hours or materials

#### Acceptance Criteria

- [ ] Display job context at top of screen:
  - Service Order number
  - Issue title
  - Property address
- [ ] Show prompt box with reminders:
  - "What you did"
  - "How long it took"
  - "Any parts or materials purchased"
- [ ] Show example phrase:
  - *"Replaced the garbage disposal, took about 2 hours, bought a new Insinkerator at Home Depot for 89 dollars"*
- [ ] Large microphone button (minimum 64px tap target)
- [ ] Tap microphone to start recording
- [ ] Visual indicator when recording is active (pulsing animation, color change)
- [ ] Live transcription displayed as user speaks
- [ ] Tap microphone again to stop recording
- [ ] Auto-stop after 3 seconds of silence (nice-to-have)
- [ ] After recording stops, automatically navigate to preview screen
- [ ] Back button returns to job list without saving

---

### Story 3: Preview and Edit Parsed Result

**As a** maintenance technician
**I want to** see the parsed details and correct any mistakes
**So that** the final submission is accurate

#### Acceptance Criteria

- [ ] Display job context at top (SO#, issue, address)
- [ ] Show parsed fields:
  - **Work Performed** (multi-line text)
  - **Hours** (number)
  - **Materials** (list with item name, cost, vendor)
- [ ] All fields are editable:
  - Tap text field to edit description
  - Tap hours field to change number
  - Tap material to edit or delete
- [ ] "Re-record" button returns to voice input screen
- [ ] "Submit" button:
  - Saves the completed job to local storage
  - Shows success confirmation (toast or modal)
  - Returns to job list
  - Job now displays as completed
- [ ] Validation: Cannot submit if description is empty
- [ ] Validation: Cannot submit if hours is empty or zero

#### Parsed Fields Structure

```json
{
  "work_description": "string",
  "hours": "number or null",
  "materials": [
    {
      "item": "string",
      "cost": "number or null",
      "vendor": "string or null"
    }
  ]
}
```

---

## Screen Wireframes

### Screen 1: Job List

```
┌─────────────────────────────────────┐
│  My Jobs                      Today │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐│
│  │ 🔵 92560                        ││
│  │ Garbage Disposal Not Working    ││
│  │ 1847 Elm St, Unit 4             ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │ 🔵 92561                        ││
│  │ Leaky Faucet in Kitchen         ││
│  │ 2301 Oak Ave, Unit 12           ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │ 🔵 92562                        ││
│  │ Front Door Won't Lock           ││
│  │ 445 Pine Rd, Unit 8             ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

### Screen 2: Voice Input

```
┌─────────────────────────────────────┐
│  ← Back                             │
├─────────────────────────────────────┤
│                                     │
│  92560 - Garbage Disposal           │
│  1847 Elm St, Unit 4                │
│                                     │
├─────────────────────────────────────┤
│                                     │
│       Tap and describe your work    │
│                                     │
│             ┌───────┐               │
│             │       │               │
│             │  🎤   │               │
│             │       │               │
│             └───────┘               │
│           Tap to speak              │
│                                     │
│  ┌─────────────────────────────────┐│
│  │  💡 Remember to mention:        ││
│  │                                 ││
│  │  • What you did                 ││
│  │  • How long it took             ││
│  │  • Any parts or materials       ││
│  └─────────────────────────────────┘│
│                                     │
│  Example: "Replaced the garbage     │
│  disposal, took about 2 hours,      │
│  bought a new Insinkerator at       │
│  Home Depot for 89 dollars"         │
│                                     │
└─────────────────────────────────────┘
```

### Screen 3: Preview & Edit

```
┌─────────────────────────────────────┐
│  ← Back                             │
├─────────────────────────────────────┤
│                                     │
│  92560 - Garbage Disposal           │
│  1847 Elm St, Unit 4                │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  Work Performed                     │
│  ┌─────────────────────────────────┐│
│  │ Replaced garbage disposal.      ││
│  │ Checked P-trap — was clogged.   ││
│  │ Cleaned and tested.             ││
│  └─────────────────────────────────┘│
│                                     │
│  Hours                              │
│  ┌─────────────────────────────────┐│
│  │ 2                               ││
│  └─────────────────────────────────┘│
│                                     │
│  Materials                          │
│  ┌─────────────────────────────────┐│
│  │ Insinkerator disposal - $89.00  ││
│  │ (Home Depot)                    ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │  🎤  Re-record                  ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │        ✓  Submit                ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

---

## LLM Parsing Specification

### Input

Raw transcription text from speech-to-text.

### Prompt

```
You are a property maintenance assistant. Parse this technician's
spoken job description into structured fields.

Extract:
1. work_description: What was done (clean, professional sentences)
2. hours: Time spent (number only, e.g., 2 or 1.5)
3. materials: List of parts/materials with costs if mentioned

Rules:
- Remove filler words (uh, um, like, you know)
- Expand common abbreviations:
  - GD = garbage disposal
  - P-trap = P-trap (keep as-is, it's correct)
  - WH = water heater
  - AC = air conditioning
  - GFCI = GFCI outlet
- Structure description into clear, professional sentences
- If hours not mentioned, return null
- If no materials mentioned, return empty array
- If cost not mentioned for a material, return null for cost

Return JSON only, no explanation:
{
  "work_description": "string",
  "hours": number or null,
  "materials": [
    {"item": "string", "cost": number or null, "vendor": "string or null"}
  ]
}

Transcription:
"{raw_text}"
```

### Example Input/Output

**Input:**
```
"uh replaced the garbage disposal checked the P-trap it was clogged
cleaned it out took about two hours bought a new Insinkerator at
Home Depot for 89 dollars"
```

**Output:**
```json
{
  "work_description": "Replaced garbage disposal. Checked P-trap — was clogged. Cleaned it out.",
  "hours": 2,
  "materials": [
    {
      "item": "Insinkerator garbage disposal",
      "cost": 89,
      "vendor": "Home Depot"
    }
  ]
}
```

---

## Technical Notes

### Speech-to-Text

- Use Web Speech API (browser built-in) for POC
- Fallback message if browser doesn't support
- Request microphone permission on first use

### Storage

- Use localStorage for POC (no backend)
- Store completed jobs with timestamp

### PWA Requirements

- Installable on home screen
- Works offline for viewing jobs (nice-to-have)
- Mobile-first responsive design

---

## Out of Scope (Future)

- Real RMO integration
- QuickBooks sync
- Receipt photo capture and OCR
- GPS location tracking
- Offline voice recording with later sync
- Multi-day job history
- User authentication

---

## Impacted Files

### New Files
- `lib/models/job.dart` - Job data model
- `lib/models/parsed_timesheet.dart` - Parsed timesheet model
- `lib/models/material_item.dart` - Material model
- `lib/screens/job_list_screen.dart` - Job list view
- `lib/screens/voice_input_screen.dart` - Voice recording screen
- `lib/screens/preview_edit_screen.dart` - Preview and edit screen
- `lib/services/speech_service.dart` - Web Speech API wrapper
- `lib/services/llm_service.dart` - LLM parsing service
- `lib/services/storage_service.dart` - Local storage service
- `lib/data/mock_jobs.dart` - Mock job data
- `lib/widgets/job_card.dart` - Job card widget
- `lib/widgets/material_list_item.dart` - Material list item widget

### Modified Files
- `lib/main.dart` - Replace counter app with timesheet app
- `web/manifest.json` - PWA configuration
- `web/index.html` - PWA service worker registration

---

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
  List<MaterialItem> materials;
}
```

### MaterialItem
```dart
class MaterialItem {
  String item;
  double? cost;
  String? vendor;
}
```

---

## Test Plan

### Unit Tests
- [ ] Job model serialization/deserialization
- [ ] ParsedTimesheet model serialization/deserialization
- [ ] MaterialItem model serialization/deserialization
- [ ] LLM response parsing (valid JSON)
- [ ] LLM response parsing (edge cases: missing fields, null values)

### Widget Tests
- [ ] Job list displays all mock jobs
- [ ] Job card shows correct information (SO#, issue, address)
- [ ] Completed jobs show green checkmark indicator
- [ ] Voice input screen shows job context at top
- [ ] Voice input screen shows prompt reminders box
- [ ] Voice input screen shows example phrase
- [ ] Microphone button has minimum 64px tap target
- [ ] Recording indicator shows pulsing animation
- [ ] Live transcription displays while speaking
- [ ] Preview screen shows all parsed fields
- [ ] Preview screen fields are editable
- [ ] Re-record button navigates back to voice input
- [ ] Submit validation rejects empty description
- [ ] Submit validation rejects zero/empty hours

### Integration Tests
- [ ] Tap job card → navigate to voice input screen
- [ ] Back button on voice input → return to job list
- [ ] Complete recording → auto-navigate to preview screen
- [ ] Submit → show success toast → return to job list
- [ ] Submitted job shows green checkmark on job list
- [ ] Re-record → return to voice input with job context preserved

---

## Rollout

### Phase 1: Job List View
- Create data models (Job, ParsedTimesheet, MaterialItem)
- Create mock data with 4 sample jobs
- Build job list screen with card layout
- Implement navigation to voice input screen
- Add completed state indicator

### Phase 2: Voice Input Screen
- Build voice input screen UI per wireframe
- Implement Web Speech API integration
- Add microphone button with 64px+ tap target
- Add recording indicator (pulsing animation, color change)
- Add live transcription display
- Handle browser compatibility with fallback message
- Implement auto-stop after 3 seconds silence (nice-to-have)

### Phase 3: Preview and Edit Screen
- Build preview/edit screen UI per wireframe
- Implement LLM service for parsing transcription
- Add editable fields for all parsed data
- Add material edit/delete functionality
- Implement validation (description required, hours required)
- Add local storage persistence
- Add success confirmation toast/modal

### Phase 4: PWA Configuration
- Configure manifest.json for installability
- Add service worker for offline capability
- Test home screen installation
- Mobile-first responsive polish
- Final testing on mobile devices

---

## Success Metrics (for Demo)

1. Technician can complete a job entry in under 60 seconds
2. Voice transcription is accurate enough to require minimal edits
3. LLM correctly parses hours and materials 90%+ of the time
4. App feels faster and easier than paper to a first-time user

---

## References
- User Stories: `voice-timesheet-poc-user-stories.md`

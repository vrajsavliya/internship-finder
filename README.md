# AI Internship Finder Agent

An AI-powered Internship Discovery Platform built with **Flutter**, **Firebase**, **Grok API**, and **Tavily Search API**.

The system automatically analyzes a user's uploaded resume, extracts skills, education, projects, experience, preferred roles, and technologies, then searches the web for the most relevant internship opportunities and ranks them according to the candidate's profile.

---

# Features

## Resume Analysis

Upload Resume:

* PDF
* DOCX
* TXT

The AI extracts:

* Name
* Education
* Degree
* Skills
* Programming Languages
* Frameworks
* Projects
* Certifications
* Experience
* GitHub
* LinkedIn
* Preferred Roles

---

## Internship Discovery

Searches internships from:

* LinkedIn
* Internshala
* Wellfound
* Indeed
* Naukri
* Foundit
* Glassdoor
* Y Combinator Jobs
* Company Career Pages
* Startup Job Boards

Using:

* Tavily Search API
* Grok AI Reasoning

---

## Smart Matching Engine

Every internship is scored based on:

### Resume Match

* Skills Match
* Technology Match
* Project Relevance
* Education Match

### Internship Quality

* Company Reputation
* Remote Availability
* Stipend
* Career Growth
* Learning Opportunity

---

## AI Recommendation Engine

Grok AI evaluates:

* Why the internship is relevant
* Missing skills
* Resume improvements
* Application priority

Outputs:

```text
Match Score: 92%

Reason:
Your Flutter, Firebase, and AI experience directly matches this internship.

Missing Skills:
Docker
CI/CD

Priority:
Apply Immediately
```

---

## Internship Ranking

Internships are ranked by:

* Match Score
* Skill Relevance
* Location Preference
* Remote Preference
* Stipend
* Application Deadline

---

## Resume Improvement Suggestions

The AI identifies:

* Missing Skills
* Weak Resume Sections
* ATS Issues
* Suggested Certifications
* Suggested Projects

---

## Application Tracking

Track:

* Applied
* Interview Scheduled
* Rejected
* Offer Received
* Saved

---

## Notifications

Notify users when:

* New matching internships appear
* High-priority internships are found
* Deadlines are approaching

---

# Tech Stack

## Frontend

* Flutter
* Dart

## Backend Services

* Firebase Authentication
* Cloud Firestore

## AI Services

* Grok API

## Search Engine

* Tavily Search API

## Networking

* Dio

## State Management

* Provider

## Environment Management

* flutter_dotenv

---

# Project Architecture

```text
Flutter App
     │
     ▼
Resume Upload
     │
     ▼
Resume Analysis Engine
     │
     ├── Skills Extraction
     ├── Project Extraction
     ├── Education Extraction
     └── Role Detection
     │
     ▼
Grok AI
     │
     ├── Candidate Analysis
     ├── Match Scoring
     ├── Resume Suggestions
     └── Internship Ranking
     │
     ▼
Tavily Search API
     │
     ├── LinkedIn Internships
     ├── Internshala
     ├── Wellfound
     ├── Indeed
     ├── Startup Jobs
     └── Company Career Pages
     │
     ▼
Firestore
     │
     ▼
Application Tracking
```

---

# Environment Variables

Create:

.env

```env
# Grok API
GROK_API_KEY=

# Tavily Search
TAVILY_API_KEY=

# Firebase
FIREBASE_PROJECT_ID=

# Optional Notifications
FCM_SERVER_KEY=
```

---

# Firestore Structure

```text
users
│
└── {uid}
     │
     ├── profile
     │
     ├── resume
     │
     ├── internships
     │
     ├── applications
     │
     └── saved_jobs
```

---

# Resume Collection

```json
{
  "resumeUrl": "",
  "skills": [],
  "projects": [],
  "education": [],
  "experience": [],
  "preferredRoles": []
}
```

---

# Internship Collection

```json
{
  "internshipId": "",
  "title": "",
  "company": "",
  "location": "",
  "remote": true,
  "stipend": "",
  "skillsRequired": [],
  "applyUrl": "",
  "deadline": "",
  "matchScore": 92,
  "reason": ""
}
```

---

# Workflow

## Step 1

Upload Resume

Input:

```text
PDF Resume
```

Output:

```text
Structured Candidate Profile
```

---

## Step 2

Resume Analysis

Grok extracts:

* Skills
* Technologies
* Projects
* Education

---

## Step 3

Internship Search

Tavily searches:

```text
Flutter Internship
Firebase Internship
AI Internship
ML Internship
Software Engineering Internship
```

based on resume content.

---

## Step 4

Internship Scoring

Grok calculates:

```text
Skill Match
Project Match
Technology Match
Education Match
```

---

## Step 5

Ranking

Sort by:

```text
Highest Match Score
```

---

## Step 6

Recommendations

Generate:

```text
Why Apply
Missing Skills
Resume Suggestions
```

---

## Step 7

Save Results

Save internships to:

```text
users/{uid}/internships
```

and application tracking data to:

```text
users/{uid}/applications
```

---

# Folder Structure

```text
lib/
│
├── main.dart
│
├── screens/
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── resume_upload_screen.dart
│   ├── internship_list_screen.dart
│   ├── internship_detail_screen.dart
│   └── application_tracker_screen.dart
│
├── services/
│   ├── grok_service.dart
│   ├── tavily_service.dart
│   ├── firestore_service.dart
│   ├── resume_parser_service.dart
│   └── notification_service.dart
│
├── providers/
│   └── internship_provider.dart
│
├── models/
│   ├── internship_model.dart
│   ├── resume_model.dart
│   └── application_model.dart
│
├── data/
│   └── prompts.dart
│
└── widgets/
    └── reusable_widgets.dart
```

---

# Future Improvements

* AI Resume Builder
* AI Cover Letter Generator
* Auto Apply Agent
* LinkedIn Profile Optimization
* ATS Resume Scoring
* Interview Preparation
* Company Research Agent
* Referral Finder
* Salary Prediction
* Job Recommendation Engine

---

# Author

AI Internship Finder Agent

Built using Flutter, Firebase Authentication, Cloud Firestore, Grok API, Tavily Search API, Provider, Dio, and Flutter DotEnv.

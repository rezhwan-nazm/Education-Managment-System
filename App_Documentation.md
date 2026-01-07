# 📚 Education Management System

> A comprehensive student management application built with **Flutter** (Frontend) and **Node.js** (Backend)

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Technology Stack](#technology-stack)
3. [System Architecture](#system-architecture)
4. [Database Design](#database-design)
5. [Key Features](#key-features)
6. [Important Code Sections](#important-code-sections)
7. [API Endpoints](#api-endpoints)
8. [How to Run](#how-to-run)

---

## Overview

The **Education Management System** is a full-stack application designed to manage:
- **Student Records** (CRUD operations)
- **Subject & Grade Management**
- **Attendance Tracking**
- **Performance Statistics**

### Login Credentials
| Username | Password |
|----------|----------|
| admin    | admin123 |

---

## Technology Stack

```mermaid
flowchart LR
    subgraph Frontend["📱 Frontend (Flutter)"]
        A[GetX State Management]
        B[Material Design UI]
        C[HTTP Client]
    end
    
    subgraph Backend["🖥️ Backend (Node.js)"]
        D[Express.js Server]
        E[MySQL2 Driver]
        F[CORS Middleware]
    end
    
    subgraph Database["🗄️ Database"]
        G[(MySQL/MariaDB)]
    end
    
    C --> D
    D --> G
```

| Layer | Technology |
|-------|------------|
| **Frontend** | Flutter 3.x, Dart, GetX, Google Fonts |
| **Backend** | Node.js, Express.js, MySQL2, CORS |
| **Database** | MySQL/MariaDB (via XAMPP) |
| **State Management** | GetX (Reactive) |
| **Local Storage** | GetStorage, SharedPreferences |

---

## System Architecture

```mermaid
flowchart TB
    subgraph Flutter App
        UI[Screens/Views]
        Controllers[Controllers<br/>Auth, Student, Attendance, Theme, Feedback]
        Services[API Service]
        Models[Data Models]
        
        UI --> Controllers
        Controllers --> Services
        Controllers --> Models
    end
    
    subgraph Backend
        Express[Express Server<br/>Port 3000]
        Routes[REST API Routes]
        MySQL[(MySQL Database)]
        
        Express --> Routes
        Routes --> MySQL
    end
    
    Services -->|HTTP Requests| Express
```

### Folder Structure

```
📁 App/
├── 📁 backend/                    # Node.js Backend
│   ├── server.js                  # Main server file
│   ├── package.json               # Dependencies
│   └── start_backend.bat          # Startup script
│
├── 📁 education_app/              # Flutter Frontend
│   └── 📁 lib/
│       ├── main.dart              # App entry point
│       ├── 📁 controllers/        # Business Logic
│       │   ├── auth_controller.dart
│       │   ├── student_controller.dart
│       │   ├── attendance_controller.dart
│       │   ├── feedback_controller.dart
│       │   └── theme_controller.dart
│       ├── 📁 models/             # Data Models
│       │   ├── student.dart
│       │   ├── attendance.dart
│       │   └── feedback_model.dart
│       ├── 📁 services/           # API Communication
│       │   ├── api_service.dart
│       │   └── auth_service.dart
│       ├── 📁 views/              # UI Layer
│       │   ├── 📁 screens/
│       │   └── 📁 widgets/
│       └── 📁 routes/             # Navigation
│           └── app_routes.dart
│
└── education_app_db.sql           # Database Schema
```

---

## Database Design

```mermaid
erDiagram
    USERS {
        int id PK
        varchar username UK
        varchar password
        varchar role
        timestamp created_at
    }
    
    STUDENTS {
        varchar id PK
        varchar name
        varchar email
        varchar phone
        varchar roll_number
        varchar class_name
        date date_of_admission
        text profile_image
        varchar category
    }
    
    SUBJECTS {
        int id PK
        varchar student_id FK
        varchar name
        varchar code
        decimal credits
        varchar instructor
    }
    
    GRADES {
        int id PK
        int subject_id FK
        varchar assessment_name
        decimal marks
        decimal total_marks
        varchar grade_type
    }
    
    STUDENTS ||--o{ SUBJECTS : "has"
    SUBJECTS ||--o{ GRADES : "contains"
```

### Tables

| Table | Purpose |
|-------|---------|
| `users` | Admin login credentials |
| `students` | Student profiles (ID, name, email, phone, class, category) |
| `subjects` | Subjects enrolled per student |
| `grades` | Assessment marks (Quiz, Midterm, Final) |

---

## Key Features

### 1. 🔐 Authentication System
- Login via backend API
- Session persistence using SharedPreferences
- Logout functionality

### 2. 👨‍🎓 Student Management (CRUD)
| Operation | Description |
|-----------|-------------|
| **Create** | Add new students with subjects |
| **Read** | View all students, search, filter by category |
| **Update** | Edit student profile and subjects |
| **Delete** | Remove student records |

### 3. 📊 Grade Management
- Add grades for each subject (Quiz, Midterm, Final)
- Automatic GPA/CGPA calculation
- Letter grade conversion (A-F)

### 4. 📅 Attendance Tracking
- Mark daily attendance (Present/Absent)
- Attendance reports with date filtering
- Attendance percentage calculation

### 5. 📈 Statistics Dashboard
- Average GPA across students
- Top performing students
- Category-wise breakdown

### 6. 🌓 Theme Support
- Light/Dark mode toggle
- System theme detection

---

## Important Code Sections

### 1. Student Model (`models/student.dart`)

```dart
class Student {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String rollNumber;
  final String className;
  final List<Subject> subjects;
  final DateTime dateOfAdmission;
  final String category; // IT, Database, Network
  
  // Auto-calculated CGPA
  double get cgpa {
    if (subjects.isEmpty) return 0.0;
    double total = subjects.fold(0.0, (sum, subject) => sum + subject.gpa);
    return total / subjects.length;
  }
}
```

### 2. Grade Point Calculation (`models/student.dart`)

```dart
class Grade {
  double get percentage => (marks / totalMarks) * 100;
  
  double get gradePoint {
    if (percentage >= 90) return 4.0;  // A
    if (percentage >= 80) return 3.5;  // B
    if (percentage >= 70) return 3.0;  // C
    if (percentage >= 60) return 2.5;  // D
    if (percentage >= 50) return 2.0;  // E
    return 0.0;                        // F
  }
}
```

### 3. Student Controller - API Integration (`controllers/student_controller.dart`)

```dart
class StudentController extends GetxController {
  final students = <Student>[].obs;           // Observable list
  final filteredStudents = <Student>[].obs;   // Filtered results
  final ApiService _apiService = ApiService();
  
  Future<void> loadStudents() async {
    final fetchedStudents = await _apiService.getStudents();
    students.value = fetchedStudents;
    filterStudents();
  }
  
  Future<void> addStudent(Student student) async {
    await _apiService.addStudent(student);
    students.add(student);
  }
}
```

### 4. API Service - HTTP Requests (`services/api_service.dart`)

```dart
class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  
  Future<List<Student>> getStudents() async {
    final response = await http.get(Uri.parse('$baseUrl/students'));
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Student.fromJson(json)).toList();
    }
  }
}
```

### 5. Backend - Express Routes (`backend/server.js`)

```javascript
// Get All Students (with Subjects and Grades)
app.get('/api/students', async (req, res) => {
    const [students] = await pool.query('SELECT * FROM students');
    for (let student of students) {
        const [subjects] = await pool.execute(
            'SELECT * FROM subjects WHERE student_id = ?', [student.id]
        );
        for (let subject of subjects) {
            const [grades] = await pool.execute(
                'SELECT * FROM grades WHERE subject_id = ?', [subject.id]
            );
            subject.grades = grades;
        }
        student.subjects = subjects;
    }
    res.json(students);
});
```

---

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/login` | Authenticate user |
| `GET` | `/api/students` | Get all students with subjects & grades |
| `POST` | `/api/students` | Create new student |
| `PUT` | `/api/students/:id` | Update student by ID |
| `DELETE` | `/api/students/:id` | Delete student by ID |

### Request/Response Example

**POST /api/login**
```json
// Request
{
  "username": "admin",
  "password": "admin123"
}

// Response
{
  "success": true,
  "user": { "id": 1, "username": "admin", "role": "admin" }
}
```

---

## How to Run

### Prerequisites
- Node.js v18+
- Flutter SDK 3.x
- XAMPP (MySQL Server)

### Step 1: Setup Database
1. Start XAMPP → Start MySQL
2. Open phpMyAdmin → Create database `education_app_db`
3. Import `education_app_db.sql`

### Step 2: Start Backend
```bash
cd App\backend
npm install
.\start_backend.bat
```
✅ Expected: `Server running on http://0.0.0.0:3000`

### Step 3: Run Flutter App
```bash
cd App\education_app
flutter pub get
flutter run -d windows
```

---

## Application Screens

| Screen | Route | Purpose |
|--------|-------|---------|
| Splash | `/splash` | App loading |
| Login | `/login` | User authentication |
| Home | `/home` | Student list, search, filters |
| Add Student | `/add-student` | Create/Edit student form |
| Student Details | `/student-details` | View full profile |
| Grade Entry | `/grade-entry` | Add/Edit grades |
| Attendance | `/attendance` | Mark daily attendance |
| Attendance Report | `/attendance-report` | View attendance history |
| Statistics | `/statistics` | Performance analytics |

---

## Summary for Presentation

> [!TIP]
> **Key Points to Highlight**

1. **Full-Stack Architecture**: Flutter frontend + Node.js backend + MySQL database
2. **State Management**: GetX for reactive state updates
3. **REST API**: Standard HTTP methods (GET, POST, PUT, DELETE)
4. **Data Relationships**: Students → Subjects → Grades (nested structure)
5. **Auto Calculations**: GPA, CGPA, Attendance percentage
6. **Modern UI**: Dark/Light themes, Google Fonts, Material Design

---

*Created for Education Management System Presentation*

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const port = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Database Connection
const dbConfig = {
    host: 'localhost',
    user: 'root',      // Default XAMPP user
    password: '',      // Default XAMPP password (empty)
    database: 'education_app_db',
    multipleStatements: true
};

const pool = mysql.createPool(dbConfig);

// Test Connection
pool.getConnection()
    .then(connection => {
        console.log('Connected to MySQL database');
        connection.release();
    })
    .catch(err => {
        console.error('Error connecting to MySQL:', err);
    });

// --- API Endpoints ---

// Login
app.post('/api/login', async (req, res) => {
    const { username, password } = req.body;
    try {
        const [rows] = await pool.execute(
            'SELECT * FROM users WHERE username = ? AND password = ?',
            [username, password]
        );
        if (rows.length > 0) {
            res.json({ success: true, user: rows[0] });
        } else {
            res.status(401).json({ success: false, message: 'Invalid credentials' });
        }
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Get All Students (Deep Fetch with Subjects and Grades)
app.get('/api/students', async (req, res) => {
    try {
        // Fetch students
        const [students] = await pool.query('SELECT * FROM students');

        // Populate specific dates and integers
        for (let student of students) {
            // Convert date to ISO string if it exists
            if (student.date_of_admission) {
                student.dateOfAdmission = new Date(student.date_of_admission).toISOString();
            }

            student.rollNumber = student.roll_number;
            student.className = student.class_name;
            student.profileImage = student.profile_image || '';

            // Fetch subjects for this student
            const [subjects] = await pool.execute('SELECT * FROM subjects WHERE student_id = ?', [student.id]);

            for (let subject of subjects) {
                // Fetch grades for this subject
                const [grades] = await pool.execute('SELECT * FROM grades WHERE subject_id = ?', [subject.id]);

                subject.grades = grades.map(g => ({
                    assessmentName: g.assessment_name,
                    marks: g.marks,
                    totalMarks: g.total_marks,
                    gradeType: g.grade_type
                }));
            }

            student.subjects = subjects;
        }

        res.json(students);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: err.message });
    }
});

// Add Student
app.post('/api/students', async (req, res) => {
    const student = req.body;
    const connection = await pool.getConnection();

    try {
        await connection.beginTransaction();

        // Insert Student
        await connection.execute(
            `INSERT INTO students (id, name, email, phone, roll_number, class_name, date_of_admission, profile_image, category) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [
                student.id,
                student.name,
                student.email,
                student.phone,
                student.rollNumber,
                student.className,
                new Date(student.dateOfAdmission),
                student.profileImage,
                student.category
            ]
        );

        // Insert Subjects
        if (student.subjects && student.subjects.length > 0) {
            for (const subject of student.subjects) {
                const [subjectResult] = await connection.execute(
                    `INSERT INTO subjects (student_id, name, code, credits, instructor) 
                     VALUES (?, ?, ?, ?, ?)`,
                    [student.id, subject.name, subject.code, subject.credits, subject.instructor]
                );

                const subjectId = subjectResult.insertId;

                // Insert Grades
                if (subject.grades && subject.grades.length > 0) {
                    for (const grade of subject.grades) {
                        await connection.execute(
                            `INSERT INTO grades (subject_id, assessment_name, marks, total_marks, grade_type) 
                             VALUES (?, ?, ?, ?, ?)`,
                            [subjectId, grade.assessmentName, grade.marks, grade.totalMarks, grade.gradeType]
                        );
                    }
                }
            }
        }

        await connection.commit();
        res.json({ success: true, message: 'Student added successfully' });
    } catch (err) {
        await connection.rollback();
        console.error(err);
        res.status(500).json({ error: err.message });
    } finally {
        connection.release();
    }
});

// Update Student (Simplified - Deletes related data and recreates it for simplicity)
app.put('/api/students/:id', async (req, res) => {
    const studentId = req.params.id;
    const student = req.body;
    const connection = await pool.getConnection();

    try {
        await connection.beginTransaction();

        // Update Student Basic Info
        await connection.execute(
            `UPDATE students SET name=?, email=?, phone=?, roll_number=?, class_name=?, category=?, profile_image=? 
             WHERE id=?`,
            [student.name, student.email, student.phone, student.rollNumber, student.className, student.category, student.profileImage, studentId]
        );

        // Delete existing subjects (cascade will delete grades) - Bruteforce update
        // Note: In production, you might want to diff the data to update efficiently.
        // First get IDs of subjects to be deleted (optional logic, but CASCADE handles it if set in DB)
        // Since we are not 100% sure if user imported the CASCADE constraints, we will manually delete.

        // Get subject IDs
        const [existingSubjects] = await connection.execute('SELECT id FROM subjects WHERE student_id = ?', [studentId]);
        for (const sub of existingSubjects) {
            await connection.execute('DELETE FROM grades WHERE subject_id = ?', [sub.id]);
        }
        await connection.execute('DELETE FROM subjects WHERE student_id = ?', [studentId]);

        // Re-insert Subjects and Grades
        if (student.subjects && student.subjects.length > 0) {
            for (const subject of student.subjects) {
                const [subjectResult] = await connection.execute(
                    `INSERT INTO subjects (student_id, name, code, credits, instructor) 
                     VALUES (?, ?, ?, ?, ?)`,
                    [studentId, subject.name, subject.code, subject.credits, subject.instructor]
                );

                const newSubjectId = subjectResult.insertId;

                if (subject.grades && subject.grades.length > 0) {
                    for (const grade of subject.grades) {
                        await connection.execute(
                            `INSERT INTO grades (subject_id, assessment_name, marks, total_marks, grade_type) 
                             VALUES (?, ?, ?, ?, ?)`,
                            [newSubjectId, grade.assessmentName, grade.marks, grade.totalMarks, grade.gradeType]
                        );
                    }
                }
            }
        }

        await connection.commit();
        res.json({ success: true, message: 'Student updated successfully' });
    } catch (err) {
        await connection.rollback();
        console.error(err);
        res.status(500).json({ error: err.message });
    } finally {
        connection.release();
    }
});

// Delete Student
app.delete('/api/students/:id', async (req, res) => {
    const studentId = req.params.id;
    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        // Manual cleanup to ensure consistency even if foreign keys are missing
        const [existingSubjects] = await connection.execute('SELECT id FROM subjects WHERE student_id = ?', [studentId]);
        for (const sub of existingSubjects) {
            await connection.execute('DELETE FROM grades WHERE subject_id = ?', [sub.id]);
        }
        await connection.execute('DELETE FROM subjects WHERE student_id = ?', [studentId]);

        await connection.execute('DELETE FROM students WHERE id = ?', [studentId]);

        await connection.commit();
        res.json({ success: true });
    } catch (err) {
        await connection.rollback();
        console.error(err);
        res.status(500).json({ error: err.message });
    } finally {
        connection.release();
    }
});

app.listen(port, '0.0.0.0', () => {
    console.log(`Server running on http://0.0.0.0:${port}`);
});

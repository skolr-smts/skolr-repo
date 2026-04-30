const express = require('express');
const admin = require('firebase-admin');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

// ─── Initialize Firebase Admin ───────────────────────────────────────────────
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore(); // Firestore database
const app = express();

// ─── Middleware ───────────────────────────────────────────────────────────────
app.use(cors());                  // Allow requests from Flutter app
app.use(express.json());          // Parse JSON request bodies

// ─── Helper: generate a JWT token ─────────────────────────────────────────────
function generateToken(userId, email) {
  return jwt.sign(
    { uid: userId, email: email },
    process.env.JWT_SECRET,
    { expiresIn: '7d' }           // Token expires in 7 days
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  ROUTE 1: REGISTER a new student
//  POST /api/register
//  Body: { email, password, name, studentId }
// ─────────────────────────────────────────────────────────────────────────────
app.post('/api/register', async (req, res) => {
  try {
    const { email, password, name, studentId } = req.body;

    // 1. Validate inputs
    if (!email || !password || !name) {
      return res.status(400).json({
        success: false,
        message: 'Email, password, and name are required.',
      });
    }

    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters.',
      });
    }

    // 2. Create the user in Firebase Authentication
    const userRecord = await admin.auth().createUser({
      email: email,
      password: password,
      displayName: name,
    });

    // 3. Hash the password before saving to Firestore
    const hashedPassword = await bcrypt.hash(password, 10);

    // 4. Save extra user details to Firestore
    await db.collection('users').doc(userRecord.uid).set({
      uid: userRecord.uid,
      name: name,
      email: email,
      studentId: studentId || '',
      password: hashedPassword,           // Stored as hashed, never plain text
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // 5. Generate a JWT token for the new user
    const token = generateToken(userRecord.uid, email);

    return res.status(201).json({
      success: true,
      message: 'Account created successfully!',
      token: token,
      user: {
        uid: userRecord.uid,
        name: name,
        email: email,
        studentId: studentId || '',
      },
    });

  } catch (error) {
    console.error('Register error:', error);

    // Firebase-specific error codes
    if (error.code === 'auth/email-already-exists') {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }
    if (error.code === 'auth/invalid-email') {
      return res.status(400).json({ success: false, message: 'Invalid email address.' });
    }

    return res.status(500).json({
      success: false,
      message: 'Something went wrong. Please try again.',
    });
  }
});

// ─────────────────────────────────────────────────────────────────────────────
//  ROUTE 2: LOGIN an existing student
//  POST /api/login
//  Body: { email, password }  OR  { studentId, password }
// ─────────────────────────────────────────────────────────────────────────────
app.post('/api/login', async (req, res) => {
  try {
    const { email, studentId, password } = req.body;

    if (!password || (!email && !studentId)) {
      return res.status(400).json({
        success: false,
        message: 'Please provide email (or student ID) and password.',
      });
    }

    let userDoc = null;

    if (email) {
      // ── Login with email ──────────────────────────────────────────────────
      const snapshot = await db
        .collection('users')
        .where('email', '==', email.toLowerCase().trim())
        .limit(1)
        .get();

      if (snapshot.empty) {
        return res.status(404).json({
          success: false,
          message: 'No account found with this email.',
        });
      }
      userDoc = snapshot.docs[0].data();

    } else {
      // ── Login with student ID ─────────────────────────────────────────────
      const snapshot = await db
        .collection('users')
        .where('studentId', '==', studentId.trim())
        .limit(1)
        .get();

      if (snapshot.empty) {
        return res.status(404).json({
          success: false,
          message: 'No account found with this Student ID.',
        });
      }
      userDoc = snapshot.docs[0].data();
    }

    // ── Check the password ────────────────────────────────────────────────────
    const passwordMatches = await bcrypt.compare(password, userDoc.password);

    if (!passwordMatches) {
      return res.status(401).json({
        success: false,
        message: 'Incorrect password. Please try again.',
      });
    }

    // ── Generate token and respond ────────────────────────────────────────────
    const token = generateToken(userDoc.uid, userDoc.email);

    return res.status(200).json({
      success: true,
      message: 'Login successful!',
      token: token,
      user: {
        uid: userDoc.uid,
        name: userDoc.name,
        email: userDoc.email,
        studentId: userDoc.studentId,
      },
    });

  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({
      success: false,
      message: 'Something went wrong. Please try again.',
    });
  }
});

// ─────────────────────────────────────────────────────────────────────────────
//  ROUTE 3: GET user profile (protected — needs token)
//  GET /api/profile
//  Header: Authorization: Bearer <token>
// ─────────────────────────────────────────────────────────────────────────────
app.get('/api/profile', async (req, res) => {
  try {
    // 1. Get token from Authorization header
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ success: false, message: 'No token provided.' });
    }

    const token = authHeader.split(' ')[1];

    // 2. Verify the JWT token
    let decoded;
    try {
      decoded = jwt.verify(token, process.env.JWT_SECRET);
    } catch (e) {
      return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
    }

    // 3. Fetch user from Firestore using the uid from the token
    const userDoc = await db.collection('users').doc(decoded.uid).get();

    if (!userDoc.exists) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    const userData = userDoc.data();

    return res.status(200).json({
      success: true,
      user: {
        uid: userData.uid,
        name: userData.name,
        email: userData.email,
        studentId: userData.studentId,
      },
    });

  } catch (error) {
    console.error('Profile error:', error);
    return res.status(500).json({ success: false, message: 'Something went wrong.' });
  }
});

// ─────────────────────────────────────────────────────────────────────────────
//  ROUTE 4: Health check — just to test the server is running
//  GET /
// ─────────────────────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({ message: 'Skolr API is running!' });
});

// ─── Start the server ─────────────────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`✅ Skolr server running on http://localhost:${PORT}`);
});
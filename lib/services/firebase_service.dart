import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';


class FirebaseService {
  // Instances
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  
  // Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String challengesCollection = 'challenges';
  static const String recipesCollection = 'recipes';
  static const String carbonDataCollection = 'carbon_data';
  
  // Getters
  static FirebaseAuth get auth => _auth;
  static FirebaseFirestore get firestore => _firestore;
  static FirebaseStorage get storage => _storage;
  
  // Current User
  static User? get currentUser => _auth.currentUser;
  static String? get currentUserId => _auth.currentUser?.uid;
  
  // User Stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  // Sign Up
  static Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
  
  // Sign In
  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
  
  // Sign Out
  static Future<void> signOut() async {
    await _auth.signOut();
  }
  
  // Create User Document
  static Future<void> createUserDocument({
    required String uid,
    required Map<String, dynamic> userData,
  }) async {
    await _firestore.collection(usersCollection).doc(uid).set(userData);
  }
  
  // Get User Document
  static Future<DocumentSnapshot> getUserDocument(String uid) async {
    return await _firestore.collection(usersCollection).doc(uid).get();
  }
  
  // Update User Document
  static Future<void> updateUserDocument({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(usersCollection).doc(uid).update(data);
  }
  
  // Add Document to Collection
  static Future<DocumentReference> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    return await _firestore.collection(collection).add(data);
  }
  
  // Get Collection Stream
  static Stream<QuerySnapshot> getCollectionStream(String collection) {
    return _firestore.collection(collection).snapshots();
  }
  
  // Get Document Stream
  static Stream<DocumentSnapshot> getDocumentStream({
    required String collection,
    required String docId,
  }) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }
  
  // Delete Document
  static Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    await _firestore.collection(collection).doc(docId).delete();
  }
  
  // Upload File to Storage
  static Future<String> uploadFile({
    required String path,
    required String fileName,
    required List<int> fileBytes,
  }) async {
    Reference ref = _storage.ref().child('$path/$fileName');
    UploadTask uploadTask = ref.putData(Uint8List.fromList(fileBytes));
    TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }
  
  // Password Reset
  static Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
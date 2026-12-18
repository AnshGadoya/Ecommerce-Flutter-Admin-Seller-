import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

FirebaseAuth auth = FirebaseAuth.instance;
FirebaseFirestore firestore = FirebaseFirestore.instance;
User? get currentUser => auth.currentUser;
String get currentUid => auth.currentUser?.uid ?? '';

const vendorController = "Vendors";
const productCollection = "products";
const chatsCollection = "chats";
const messagesCollection = "message";
const orderCollection = "order";

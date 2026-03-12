// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   final User? user = FirebaseAuth.instance.currentUser;
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;

//   String name = "";
//   String email = "";
//   String profileImage = "";

//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadProfile();
//   }

//   // 🟢 READ user data
//   Future<void> _loadProfile() async {
//     final doc =
//         await firestore.collection("users").doc(user!.uid).get();

//     if (doc.exists) {
//       setState(() {
//         name = doc["name"];
//         email = doc["email"];
//         profileImage = doc["profileImage"];
//         isLoading = false;
//       });
//     } else {
//       // create if not exist
//       await firestore.collection("users").doc(user!.uid).set({
//         "name": user!.displayName ?? "New User",
//         "email": user!.email ?? "",
//         "profileImage": "",
//       });
//       _loadProfile();
//     }
//   }

//   // 📸 PICK image
//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery);

//     if (picked == null) return;
//     File file = File(picked.path);

//     final ref = FirebaseStorage.instance
//         .ref()
//         .child("profile_images")
//         .child("${user!.uid}.jpg");

//     await ref.putFile(file);
//     final url = await ref.getDownloadURL();

//     await firestore.collection("users").doc(user!.uid).update({
//       "profileImage": url,
//     });

//     setState(() => profileImage = url);
//   }

//   // ✏️ Edit name
//   void _editName() {
//     final controller = TextEditingController(text: name);
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Edit Name"),
//         content: TextField(controller: controller),
//         actions: [
//           TextButton(
//             onPressed: () =>
//                 Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () async {
//               await firestore
//                   .collection("users")
//                   .doc(user!.uid)
//                   .update({"name": controller.text});
//               setState(() => name = controller.text);
//               Navigator.pop(context);
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   // ❌ Delete Account (DELETE profile)
//   Future<void> _deleteAccount() async {
//     await firestore.collection("users").doc(user!.uid).delete();
//     await FirebaseAuth.instance.currentUser!.delete();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//     return Scaffold(
//       backgroundColor: const Color(0xFF122118),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             const SizedBox(height: 30),

//             // 👤 Profile Image
//             GestureDetector(
//               onTap: _pickImage,
//               child: CircleAvatar(
//                 radius: 60,
//                 backgroundImage:
//                     profileImage.isNotEmpty
//                         ? NetworkImage(profileImage)
//                         : const AssetImage("assets/images/default.png")
//                             as ImageProvider,
//                 child: Align(
//                   alignment: Alignment.bottomRight,
//                   child: CircleAvatar(
//                     radius: 18,
//                     backgroundColor: Colors.green,
//                     child: const Icon(Icons.edit, size: 18, color: Colors.white),
//                   ),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 15),

//             // 👤 Display Name
//             GestureDetector(
//               onTap: _editName,
//               child: Text(
//                 name,
//                 style: GoogleFonts.splineSans(
//                   fontSize: 22,
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),

//             const SizedBox(height: 5),

//             // ✉ Email
//             Text(
//               email,
//               style: const TextStyle(color: Color(0xFF95c6a9), fontSize: 15),
//             ),

//             const SizedBox(height: 20),
//             const Divider(color: Color(0xFF95c6a9), thickness: 0.3),

//             // 📌 HELP
//             ListTile(
//               leading: const Icon(Icons.help_outline, color: Colors.white),
//               title: const Text("Help", style: TextStyle(color: Colors.white)),
//               onTap: () {},
//             ),

//             // ☎ Customer Service
//             ListTile(
//               leading: const Icon(Icons.support_agent, color: Colors.white),
//               title: const Text("Customer Service",
//                   style: TextStyle(color: Colors.white)),
//               onTap: () {},
//             ),

//             // 🗑 Delete Account
//             ListTile(
//               leading: const Icon(Icons.delete, color: Colors.red),
//               title: const Text("Delete Account",
//                   style: TextStyle(color: Colors.red)),
//               onTap: _deleteAccount,
//             ),

//             const SizedBox(height: 50),
//           ],
//         ),
//       ),
//     );
//   }
// }

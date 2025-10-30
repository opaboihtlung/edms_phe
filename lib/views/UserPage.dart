import 'package:edms_phe/models/UserModel.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/UserController.dart';

class UserPage extends StatelessWidget {
  final UserController controller;

  UserPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    final user = controller.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Employee Bio")),
        body: Center(child: Text("No user found.")),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------- Top Header -----------
            Container(
              color: Colors.blue.shade900,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Image.asset('assets/logo.png', height: 60, width: 60),
                  SizedBox(width: 12),
                 Text(
                      "PUBLIC HEALTH ENGINEERING\nDEPARTMENT, Mizoram",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        height: 1.4,
                        letterSpacing: 0.5,
                      ),
                    ),
                ],
              ),
            ),

    // ----------- Employee Details -----------
Padding(
  padding: EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Employee Bio",
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      SizedBox(height: 16),

      // All Employee Info in One Card
      Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: user.avatar != null
                        ? NetworkImage('https://staging.egovmz.in/${user.avatar}')
                        : null,
                    child: user.avatar == null
                        ? Icon(Icons.person, size: 40)
                        : null,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text(
                          "Employment Type: ${user.employmentType ?? '-'}",
                         
                        ),
                        
                        Text("Employee Code: ${user.employeeCode ?? '-'}"),
                        Text("Designation: ${user.designation ?? '-'}"),
                        Text("Office: ${user.office?.name ?? '-'}"),
                      ],
                    ),
                  )
                ],
              ),
             
              
              // Divider
              // Divider(color: Colors.grey.shade300),
             

              // Other Info
              infoRow("Email", user.email ?? '-'),
              infoRow("Contact", user.mobile ?? '-'),
              infoRow("Parent Name", user.parentName ?? '-'),
              infoRow("Date of Birth", user.dateOfBirth ?? '-'),
              infoRow("Address", user.address ?? '-'),
              infoRow("Education Qln.", user.educationalQln ?? '-'),
              infoRow("Technical Qln.", user.technicalQln ?? '-'),
              infoRow("Workplace", user.workplace ?? '-'),
              infoRow("Date of Initial Engagement", user.dateOfEngagement ?? '-'),
              infoRow("Engagement Card No.", user.engagementCardNo ?? '-'),
            ],
          ),
        ),
      ),
      SizedBox(height: 16),

                // ----------- Uploaded Documents -----------
 Center(child: Text("Uploaded Documents", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
SizedBox(height: 12),

user.documents.isNotEmpty
    ? Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2, // Increased from 2
                    child: Text(
                      "Type",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2, // Kept same
                    child: Text(
                      "Upload Date",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1, // Kept same but we'll adjust the content
                    child: Text(
                      "Actions",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Table Rows
            ...user.documents.map((doc) {
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2, // Increased from 2
                      child: Text(
                        doc.type?.name ?? doc.name ?? 'Document',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2, // Kept same
                      child: Text(
                        doc.uploadDate ?? '-',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        // Remove width constraint and let it take available space
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // View Button
                            Container(
                              width: 30,
                              height: 30,
                              child: IconButton(
                                onPressed: () {
                                  _viewDocument(context, doc);
                                },
                                icon: Icon(Icons.remove_red_eye, size: 20),
                                color: Colors.blue,
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                tooltip: 'View',
                              ),
                            ),
                            // Download Button
                            Container(
                              width: 30,
                              height: 30,
                              child: IconButton(
                                onPressed: () {
                                  _downloadDocument(context, doc);
                                },
                                icon: Icon(Icons.download, size: 20),
                                color: Colors.blue,
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                                tooltip: 'Download',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      )
    : Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            "No documents uploaded",
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      ),
                  SizedBox(height: 16),
                  // ----------- Remuneration Details -----------
                  Center(child: Text("Remuneration Detail", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  SizedBox(height: 8),
                  user.remunerationDetail != null
                      ? Card(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                infoRow("Remuneration", "₹ ${user.remunerationDetail!.remuneration ?? '-'}"),
                                infoRow("Pay Matrix", user.remunerationDetail!.payMatrix ?? '-'),
                                infoRow("Medical Allowance (%)", user.remunerationDetail!.medicalPercentage ?? '-'),
                                infoRow("Medical Allowance", "₹ ${user.remunerationDetail!.medicalAmount ?? '-'}"),
                                infoRow("Total", "₹ ${user.remunerationDetail!.total ?? '-'}"),
                                infoRow("Monthly Remuneration", "₹ ${user.remunerationDetail!.roundTotal ?? '-'}"),
                                infoRow("Date of next Increment", user.remunerationDetail!.nextIncrementDate ?? '-'),
                              ],
                            ),
                          ),
                        )
                      : Text("No remuneration details"),

                  SizedBox(height: 16),

                  // ----------- Transfer History -----------
                 // ----------- Transfer History -----------
// ----------- Transfer History -----------
// ----------- Transfer History -----------
Center(child: Text("Transfer History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
SizedBox(height: 12),

user.transfers.isNotEmpty
    ? Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Transfer Date",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Office Transfer",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                 Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20.0), // Adds extra right padding
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "Transfer Order",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ),
                ),
                ],
              ),
            ),
            
            // Table Rows - Fixed this part
            ...user.transfers.asMap().entries.map((entry) {
              final index = entry.key;
              final transfer = entry.value;
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TRANSFER #${index + 1}",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            transfer.transferDate ?? '-',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "From ${transfer.oldOffice?.name ?? '-'}",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "To ${transfer.newOffice?.name ?? '-'}",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                Expanded(
                      flex: 1,
                      child: Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: transfer.supportingDocument != null 
                              ? [
                                  // View Button
                                  Container(
                                    width: 28,
                                    height: 28,
                                    child: IconButton(
                                      onPressed: () {
                                        _viewTransferDocument(context, transfer);
                                      },
                                      icon: Icon(Icons.remove_red_eye, size: 20),
                                      color: Colors.blue,
                                      padding: EdgeInsets.zero,
                                      constraints: BoxConstraints(),
                                      tooltip: 'View Transfer Order',
                                    ),
                                  ),
                                  // Download Button
                                  Container(
                                    width: 28,
                                    height: 28,
                                    child: IconButton(
                                      onPressed: () {
                                        _downloadTransferDocument(context, transfer);
                                      },
                                      icon: Icon(Icons.download, size: 20),
                                      color: Colors.blue,
                                      padding: EdgeInsets.zero,
                                      constraints: BoxConstraints(),
                                      tooltip: 'Download Transfer Order',
                                    ),
                                  ),
                                ]
                              : [
                                  Text(
                                    "N/A",
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(), // Don't forget .toList() here
          ],
        ),
      )
    : Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            "No transfer history found",
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      ),
    SizedBox(height: 16),
                  // ----------- Engagement Cards -----------
                  Center(child: Text("Engagement Cards", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  SizedBox(height: 8),
                  user.engagementCards.isNotEmpty
                      ? Column(
                          children: user.engagementCards.map((card) {
                            return Card(
                              child: ListTile(
                                title: Text(card.cardNumber ?? '-'),
                                subtitle: Text("Workplace: ${card.workplace ?? '-'}"),
                              ),
                            );
                          }).toList(),
                        )
                      : Center(child: Text("No engagement card generated")),

                  SizedBox(height: 24),
                ],
              ),
            ),

            // ----------- Footer -----------
            Container(
              color: Colors.grey.shade200,
              width: double.infinity,
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Crafted with care by Mizoram State e-Governance Society",
                    style: TextStyle(fontSize: 14),
                  ),
                  Text(
                    "© 2025 EDMS-PHED (GoM). All rights reserved",
                    style: TextStyle(fontSize: 14),
                  ),
                  Text(
                    "Contact Us | Privacy Policy",
                    style: TextStyle(fontSize: 14, color: Colors.blue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text("$label:")),
          Expanded(flex: 5, child: Text(value)),
        ],
      ),
    );
  }

  // void _viewDocument(BuildContext context, dynamic doc) {
  //   // Implement document viewing logic here
  //   if (doc.path != null) {
  //     String documentUrl = 'https://staging.egovmz.in/${doc.path}';
      
  //     // You can use a dialog, bottom sheet, or navigate to a new screen
  //     showDialog(
  //       context: context,
  //       builder: (context) => AlertDialog(
  //         title: Text(doc.type?.name ?? 'Document'),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             if (doc.mime != null && doc.mime!.startsWith('image/'))
  //               Image.network(documentUrl)
  //             else
  //               Text('Document: ${doc.name ?? 'Unknown'}'),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: Text('Close'),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
void _viewTransferDocument(BuildContext context, Transfer transfer) {
  if (transfer.supportingDocument != null) {
    String documentUrl = 'https://staging.egovmz.in/${transfer.supportingDocument}';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Transfer Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (transfer.supportingDocument!.endsWith('.jpg') || 
                transfer.supportingDocument!.endsWith('.jpeg') ||
                transfer.supportingDocument!.endsWith('.png'))
              Image.network(documentUrl)
            else
              Text('Transfer Order Document\n\nPreview not available for PDF. Use download instead.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}

void _downloadTransferDocument(BuildContext context, Transfer transfer) {
  if (transfer.supportingDocument != null) {
    String documentUrl = 'https://staging.egovmz.in/${transfer.supportingDocument}';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Download Transfer Order'),
        content: Text('Do you want to download the transfer order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startDownload(context, documentUrl, 'transfer_order_${transfer.transferDate}.pdf');
            },
            child: Text('Download'),
          ),
        ],
      ),
    );
  }
}

 void _viewDocument(BuildContext context, dynamic doc) {
  if (doc.path != null) {
    String documentUrl = 'https://staging.egovmz.in/${doc.path}';
    
    // You can use a dialog or navigate to a document viewer screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc.type?.name ?? 'Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (doc.mime != null && doc.mime!.startsWith('image/'))
              Image.network(documentUrl)
            else
              Text('Document: ${doc.name ?? 'Unknown'}\n\nPreview not available. Use download instead.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}

void _downloadDocument(BuildContext context, dynamic doc) {
  if (doc.path != null) {
    String documentUrl = 'https://staging.egovmz.in/${doc.path}';
    
    // Show download confirmation
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Download Document'),
        content: Text('Do you want to download ${doc.type?.name ?? doc.name ?? 'this document'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Pass context to _startDownload
              _startDownload(context, documentUrl, doc.name ?? 'document');
            },
            child: Text('Download'),
          ),
        ],
      ),
    );
  }
}

void _startDownload(BuildContext context, String url, String fileName) {
  // Implement your download logic here
  // You can use packages like:
  // - dio: for HTTP requests
  // - permission_handler: for storage permissions
  // - flutter_downloader: for background downloads
  // - open_file: to open downloaded files
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Downloading $fileName...'),
      duration: Duration(seconds: 2),
    ),
  );
  
  // Actual download implementation would go here
}
}
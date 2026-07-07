import 'dart:typed_data';
import '../repositories/ticket_repository.dart';

class UploadFileUseCase {
  final TicketRepository repository;
  UploadFileUseCase(this.repository);

  Future<String?> call({
    required String bucket,
    required String path,
    required Uint8List fileBytes,
  }) {
    return repository.uploadFile(
      bucket: bucket,
      path: path,
      fileBytes: fileBytes,
    );
  }
}

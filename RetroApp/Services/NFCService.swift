import Foundation
import CoreNFC

@MainActor
class NFCService: NSObject, ObservableObject {
    @Published var detectedUserId: UUID?
    @Published var isScanning = false
    @Published var errorMessage: String?

    private var nfcSession: NFCNDEFReaderSession?
    private let currentUserId: UUID

    init(currentUserId: UUID) {
        self.currentUserId = currentUserId
        super.init()
    }

    // Start NFC session to broadcast AND read
    func startPaperclipSession() {
        guard NFCNDEFReaderSession.readingAvailable else {
            errorMessage = "NFC is not available on this device"
            return
        }

        nfcSession = NFCNDEFReaderSession(
            delegate: self,
            queue: nil,
            invalidateAfterFirstRead: false
        )
        nfcSession?.alertMessage = "Hold phones together to paperclip"
        nfcSession?.begin()
        isScanning = true
    }

    func stopSession() {
        nfcSession?.invalidate()
        isScanning = false
    }

    // Create NDEF message with user ID
    private func createUserMessage() -> NFCNDEFMessage {
        let payload = NFCNDEFPayload(
            format: .nfcWellKnown,
            type: "T".data(using: .utf8)!,
            identifier: Data(),
            payload: currentUserId.uuidString.data(using: .utf8)!
        )
        return NFCNDEFMessage(records: [payload])
    }
}

extension NFCService: NFCNDEFReaderSessionDelegate {
    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        guard let message = messages.first,
              let record = message.records.first,
              let userIdString = String(data: record.payload, encoding: .utf8),
              let userId = UUID(uuidString: userIdString) else {
            return
        }

        Task { @MainActor in
            detectedUserId = userId
            session.alertMessage = "Paperclip detected!"
        }
    }

    nonisolated func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        Task { @MainActor in
            isScanning = false
            if let nfcError = error as? NFCReaderError,
               nfcError.code != .readerSessionInvalidationErrorFirstNDEFTagRead &&
               nfcError.code != .readerSessionInvalidationErrorUserCanceled {
                errorMessage = error.localizedDescription
            }
        }
    }
}

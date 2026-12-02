
import SwiftUI

struct ContentView: View {

    @State private var username = ""
    @State private var password = ""

    @State private var recipient = ""
    @State private var sender = ""
    @State private var message = "Hello from Apple SDK!"
    @State private var isFlash = false

    @State private var responseText = "Waiting for request..."
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {

            header

            Form {
                Section("Credentials") {
                    TextField("Username", text: $username)

                    SecureField("Password", text: $password)
                }

                Section("SMS") {
                    TextField("Recipient", text: $recipient)

                    TextField("Sender number", text: $sender)

                    TextEditor(text: $message)
                        .frame(minHeight: 80)

                    Toggle("Flash SMS", isOn: $isFlash)
                }

                Section("Operations") {
                    HStack {

                        Button {
                            Task {
                                await sendREST()
                            }
                        } label: {
                            Label("Send via REST", systemImage: "globe")
                        }
                        .disabled(isLoading)

                        Button {
                            Task {
                                await sendSOAP()
                            }
                        } label: {
                            Label("Send via SOAP", systemImage: "network")
                        }
                        .disabled(isLoading)
                    }
                }
            }

            responseSection
        }
        .padding(24)
        .frame(minWidth: 600, minHeight: 650)
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "message.badge.filled.fill")
                .font(.system(size: 40))
                .foregroundStyle(.blue)

            Text("SMS SDK Tester")
                .font(.largeTitle.bold())

            Text("REST and SOAP API testing")
                .foregroundStyle(.secondary)
        }
    }

    private var responseSection: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                Text("API Response")
                    .font(.headline)

                Spacer()

                if isLoading {
                    ProgressView()
                        .controlSize(.small)

                    Text("Requesting...")
                        .foregroundStyle(.secondary)
                }
            }

            ScrollView {
                Text(responseText)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 150, maxHeight: 250)
            .padding(12)
            .background(Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    @MainActor
    private func sendREST() async {
        isLoading = true
        responseText = "Sending REST request..."

        defer {
            isLoading = false
        }

        do {
            let client = RestClient(
                user: username,
                pass: password
            )

            let result = try await client.SendSMS(
                to: recipient,
                from: sender,
                text: message,
                isflash: isFlash
            )

            responseText = result

        } catch {
            responseText = "REST error: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func sendSOAP() async {
        isLoading = true
        responseText = "Sending SOAP request..."

        defer {
            isLoading = false
        }

        do {
            let client = SoapClient(
                user: username,
                pass: password
            )

            let result = try await client.SendSimpleSMS2(
                to: recipient,
                from: sender,
                text: message,
                isflash: isFlash
            )

            responseText = result

        } catch {
            responseText = "SOAP error: \(error.localizedDescription)"
        }
    }
}

#Preview {
    ContentView()
}

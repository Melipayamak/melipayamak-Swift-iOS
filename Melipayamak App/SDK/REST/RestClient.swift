//
//  RestClient.swift
//  MyApp
//
//  Created by Amirhossein Mehrvarzi on 11/30/26.
//

import Foundation

final class RestClient {

    private let SEND_EP = "https://rest.payamak-panel.com/api/SendSMS/"
    private let SMART_EP = "https://rest.payamak-panel.com/api/SmartSMS/"
    private let SHARED_EP = "https://rest.payamak-panel.com/api/ShareService/"
    private let VOICE_EP = "https://rest.payamak-panel.com/api/Voice/"

    private let username: String
    private let password: String

    init(user: String, pass: String) {
        self.username = user
        self.password = pass
    }
    
    private func invoke(url: String, params: [String: Any]) async throws -> String {

        guard let _url = URL(string: url) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: _url)
        request.httpMethod = "POST"

        request.setValue(
            "application/json; charset=utf-8",
            forHTTPHeaderField: "Content-Type"
        )

        var body = params
        body["username"] = username
        body["password"] = password

        request.httpBody = try JSONSerialization.data(
            withJSONObject: body,
            options: []
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(
                domain: "RestClient",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP error: \(httpResponse.statusCode)"
                ]
            )
        }
        
        return String(
            data: data,
            encoding: .utf8
        ) ?? "Empty response"
    }

    
    // MARK: - SMS Operations
    

    
    func SendSMS(to: String, from: String, text: String, isflash: Bool
        ) async throws -> String {
    
        let parameters: [String: Any] = [
            "from": from,
            "to": to,
            "text": text,
            "isflash": isflash
        ]
        
        return try await invoke(
            url: SEND_EP + "SendSMS",
            params: parameters
        )
    }

    func SendByBaseNumber(text: String, to: String, bodyId: Int32
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "text": text,
            "to": to,
            "bodyId": bodyId
        ]
        
        return try await invoke(
            url: SEND_EP + "SendByBaseNumber",
            params: parameters
        )
    }
    
    func GetDeliveries2(recid: Int32) async throws -> String {
        
        let parameters: [String: Any] = [
            "recid": recid
        ]
        
        return try await invoke(
            url: SEND_EP + "GetDeliveries2",
            params: parameters
        )
    }
    
    //
    func GetMessages(location: Int, from: String, index: String, count: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "location": location,
            "from": from,
            "index": index,
            "count": count
        ]
        
        return try await invoke(
            url: SEND_EP + "GetMessages",
            params: parameters
        )
    }
    
    func GetCredit() async throws -> String
    {
        let parameters: [String: Any] = [:]
        
        return try await invoke(
            url: SEND_EP + "GetCredit",
            params: parameters
        )
    }
    
    func GetBasePrice() async throws -> String
    {
        let parameters: [String: Any] = [:]
        
        return try await invoke(
            url: SEND_EP + "GetBasePrice",
            params: parameters
        )
    }
    
    func GetUserNumbers() async throws -> String
    {
        let parameters: [String: Any] = [:]
        
        return try await invoke(
            url: SEND_EP + "GetUserNumbers",
            params: parameters
        )
    }

    // MARK: - v2
    
    func SendMultipleSMS(to: [String], from: String, messages: [String]
        ) async throws -> String {

        // sample validation from the invoker
        guard to.count == messages.count else {
            throw NSError(
                domain: "RestClient",
                code: -1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Recipients and messages must have equal lengths."
                ]
            )
        }

        let parameters: [String: Any] = [
            "from": from,
            "to": to,
            "text": messages
        ]
        
        return try await invoke(
            url: SEND_EP + "SendMultipleSMS",
            params: parameters
        )
    }

    func SendOTP(to: String, from: String, code: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "to": to,
            "from": from,
            "code": code
        ]
        
        return try await invoke(
            url: SEND_EP + "SendOTP",
            params: parameters
        )
    }

    func SendMultipleSMS(from: String, to: [String], text: [String]
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "from": from,
            "to": to,
            "text": text
        ]
        
        return try await invoke(
            url: SEND_EP + "SendMultipleSMS",
            params: parameters
        )
    }

    func SendSchedule(text: String, to: String, from: String, scheduleDate: Date, period: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "text": text,
            "to": to,
            "from": from,
            "scheduleDate": scheduleDate,
            "period": period
        ]
        
        return try await invoke(
            url: SEND_EP + "SendSchedule",
            params: parameters
        )
    }

    func GetDeliveries(recID: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recID": recID
        ]
        
        return try await invoke(
            url: SEND_EP + "GetDeliveries",
            params: parameters
        )
    }

    func GetNewDeliveries(recIDs: [String]
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recID": recIDs
        ]
        
        return try await invoke(
            url: SEND_EP + "GetNewDeliveries",
            params: parameters
        )
    }

    func GetDeliveries2(recID: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recID": recID
        ]
        
        return try await invoke(
            url: SEND_EP + "GetDeliveries2",
            params: parameters
        )
    }

    func GetInboxCount(isRead: Bool
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "isRead": isRead
        ]
        
        return try await invoke(
            url: SEND_EP + "GetInboxCount",
            params: parameters
        )
    }

    func GetCredit2(
        ) async throws -> String {
        
            let parameters: [String: Any] = [:]
        
        return try await invoke(
            url: SEND_EP + "GetCredit2",
            params: parameters
        )
    }

    func GetSmsPrice(irancellCount: Int, mciCount: Int, from: String, text: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "irancellCount": irancellCount,
            "mciCount": mciCount,
            "from": from,
            "text": text
        ]
        
        return try await invoke(
            url: SEND_EP + "GetSmsPrice",
            params: parameters
        )
    }

    func BaseServiceNumber(text: String, to: String, bodyId: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "text": text,
            "to": to,
            "bodyId": bodyId
        ]
        
        return try await invoke(
            url: SEND_EP + "BaseServiceNumber",
            params: parameters
        )
    }

    func BaseServiceNumberSchedule(text: String, to: String, bodyId: Int, scheduleDate: Date
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "text": text,
            "to": to,
            "bodyId": bodyId,
            "scheduleDate": scheduleDate
        ]
        
        return try await invoke(
            url: SEND_EP + "BaseServiceNumberSchedule",
            params: parameters
        )
    }

    func SendSmartSms(to: String, text: String, from: String, fromSupportOne: String, fromSupportTwo: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "to": to,
            "text": text,
            "from": from,
            "fromSupportOne": fromSupportOne,
            "fromSupportTwo": fromSupportTwo
        ]
        
        return try await invoke(
            url: SMART_EP + "Send",
            params: parameters
        )
    }

    func SendMultiple(to: [String], text: [String], from: String, fromSupportOne: String, fromSupportTwo: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "to": to,
            "text": text,
            "from": from,
            "fromSupportOne": fromSupportOne,
            "fromSupportTwo": fromSupportTwo
        ]
        
        return try await invoke(
            url: SMART_EP + "SendMultiple",
            params: parameters
        )
    }

    func GetDeliveries2(id: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "Id": id
        ]
        
        return try await invoke(
            url: SMART_EP + "GetDeliveries2",
            params: parameters
        )
    }

    func GetDeliveries(ids: [Int]
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "Ids": ids
        ]
        
        return try await invoke(
            url: SMART_EP + "GetDeliveries",
            params: parameters
        )
    }

    func AddBody(title: String, body: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "title": title,
            "body": body
        ]
        
        return try await invoke(
            url: SHARED_EP + "AddBody",
            params: parameters
        )
    }

    func EditBody(title: String, body: String, bodyId: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "title": title,
            "body": body,
            "bodyId": bodyId
        ]
        
        return try await invoke(
            url: SHARED_EP + "EditBody",
            params: parameters
        )
    }

    func DeleteBody(bodyId: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "bodyId": bodyId
        ]
        
        return try await invoke(
            url: SHARED_EP + "DeleteBody",
            params: parameters
        )
    }

    func GetBodies(
        ) async throws -> String {
        
            let parameters: [String: Any] = [:]
        
        return try await invoke(
            url: SHARED_EP + "GetBodies",
            params: parameters
        )
    }

    func SendSpeechText(text: String, to: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "text": text,
            "to": to
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendSpeechText",
            params: parameters
        )
    }

    func SendVoiceOtp(to: String, code: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "to": to,
            "code": code
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendVoiceOtp",
            params: parameters
        )
    }

    func SendSMSWithSpeechText(smsBody: String, speechBody: String, from: String, to: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "smsBody": smsBody,
            "speechBody": speechBody,
            "from": from,
            "to": to
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendSMSWithSpeechText",
            params: parameters
        )
    }

    func SendSMSWithSpeechTextBySchduleDate(smsBody: String, speechBody: String, from: String, to: String, scheduleDate: Date
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "smsBody": smsBody,
            "speechBody": speechBody,
            "from": from,
            "to": to,
            "scheduleDate": scheduleDate
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendSMSWithSpeechTextBySchduleDate",
            params: parameters
        )
    }

    func GetSendSpeechTextStatus(recId: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recId": recId
        ]
        
        return try await invoke(
            url: VOICE_EP + "GetSendSpeechTextStatus",
            params: parameters
        )
    }

    func GetSendSpeechTextStatuses(recIds: [String]
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recIds": recIds
        ]
        
        return try await invoke(
            url: VOICE_EP + "GetSendSpeechTextStatuses",
            params: parameters
        )
    }

    func GetSendSMSWithSpeechTextStatus(recId: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "recId": recId
        ]
        
        return try await invoke(
            url: VOICE_EP + "GetSendSMSWithSpeechTextStatus",
            params: parameters
        )
    }

    func SendBulkSpeechText(title: String, body: String, receivers: String, DateToSend: Date, RepeatCount: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "title": title,
            "body": body,
            "receivers": receivers,
            "DateToSend": DateToSend,
            "RepeatCount": RepeatCount
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendBulkSpeechText",
            params: parameters
        )
    }

    func SendBulkVoiceSMS(title: String, voiceFileId: Int, receivers: String, DateToSend: Date, repeatCount: Int
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "voiceFileId": voiceFileId,
            "title": title,
            "receivers": receivers,
            "DateToSend": DateToSend,
            "repeatCount": repeatCount
        ]
        
        return try await invoke(
            url: VOICE_EP + "SendBulkVoiceSMS",
            params: parameters
        )
    }

    func UploadVoiceFile(title: String, base64StringFile: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "title": title,
            "base64StringFile": base64StringFile
        ]
        
        return try await invoke(
            url: VOICE_EP + "UploadVoiceFile",
            params: parameters
        )
    }

    func UploadVoiceFileByte(title: String, file: String
        ) async throws -> String {
        
        let parameters: [String: Any] = [
            "title": title,
            "file": file
        ]
        
        return try await invoke(
            url: VOICE_EP + "UploadVoiceFileByte",
            params: parameters
        )
    }

    
}


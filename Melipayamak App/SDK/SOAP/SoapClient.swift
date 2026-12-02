//
//  SoapClient.swift
//  MyApp
//
//  Created by Amirhossein Mehrvarzi on 11/30/26.
//


import Foundation

final class SoapClient {

    private let username: String
    private let password: String

    private let namespace = "https://tempuri.org/"
    private let sendEndpoint = "https://api.payamak-panel.com/post/send.asmx"
    private let receiveEndpoint = "https://api.payamak-panel.com/post/receive.asmx"
    private let usersEndpoint = "https://api.payamak-panel.com/post/Users.asmx"
    private let contactsEndpoint = "https://api.payamak-panel.com/post/contacts.asmx"
    private let actionsEndpoint = "https://api.payamak-panel.com/post/actions.asmx"
    private let scheduleEndpoint = "https://api.payamak-panel.com/post/Schedule.asmx"
    private let voiceEndpoint = "https://api.payamak-panel.com/post/voice.asmx"
    private let newBulksEndpoint = "https://api.payamak-panel.com/post/newbulks.asmx"
    private let smartSmsEndpoint = "https://api.payamak-panel.com/post/Smartsms.asmx"
    private let blackListEndpoint = "https://api.payamak-panel.com/post/blacklist.asmx"


    init(user: String, pass: String) {
        self.username = user
        self.password = pass
    }

    // MARK: - XML Parameter Model

    private indirect enum SoapParameter {

        case value(String)
        case collection(elementName: String, values: [SoapParameter])

        static func strings(_ values: [String]) -> SoapParameter {
            .collection(
                elementName: "string",
                values: values.map { .value($0) }
            )
        }

        static func longs(_ values: [Int64]) -> SoapParameter {
            .collection(
                elementName: "long",
                values: values.map { .value(String($0)) }
            )
        }

        static func ints(_ values: [Int]) -> SoapParameter {
            .collection(
                elementName: "int",
                values: values.map { .value(String($0)) }
            )
        }

        static func dates(_ values: [Date]) -> SoapParameter {
            .collection(
                elementName: "dateTime",
                values: values.map {
                    .value(formatDate($0))
                }
            )
        }

        static func date(_ value: Date) -> SoapParameter {
            .value(formatDate(value))
        }

        private static func formatDate(_ date: Date) -> String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime,
                .withFractionalSeconds
            ]
            formatter.timeZone = TimeZone(secondsFromGMT: 0)!

            return formatter.string(from: date)
        }
    }

    // MARK: - Generic SOAP Invocation

    private func invoke(
        endpoint: String,
        operation: String,
        parameters: [(String, SoapParameter)]
    ) async throws -> String {

        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        let allParameters: [(String, SoapParameter)] = [
            ("username", .value(username)),
            ("password", .value(password))
        ] + parameters

        let envelope = makeEnvelope(
            operation: operation,
            parameters: allParameters
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "text/xml; charset=utf-8",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "\"\(namespace)\(operation)\"",
            forHTTPHeaderField: "SOAPAction"
        )

        request.httpBody = envelope.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(
                domain: "SoapClient",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP error: \(httpResponse.statusCode)"
                ]
            )
        }

        return String(data: data, encoding: .utf8) ?? "Empty response"
    }

    // MARK: - Envelope Builder

    private func makeEnvelope(
        operation: String,
        parameters: [(String, SoapParameter)]
    ) -> String {

        let parameterXML = parameters.map { name, parameter in
            buildXML(name: name, parameter: parameter)
        }.joined()

        return """
        <?xml version="1.0" encoding="utf-8"?>
        <soap:Envelope
            xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
            xmlns:xsd="http://www.w3.org/2001/XMLSchema"
            xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
            <soap:Body>
                <\(operation) xmlns="\(namespace)">
                    \(parameterXML)
                </\(operation)>
            </soap:Body>
        </soap:Envelope>
        """
    }

    // MARK: - Recursive XML Builder

    private func buildXML(
        name: String,
        parameter: SoapParameter
    ) -> String {

        switch parameter {

        case .value(let value):
            return "<\(name)>\(xmlEscape(value))</\(name)>"

        case .collection(let elementName, let values):
            let children = values.map { item in
                buildXML(name: elementName, parameter: item)
            }.joined()

            return "<\(name)>\(children)</\(name)>"
        }
    }

    // MARK: - XML Escaping

    private func xmlEscape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }

    // MARK: - SMS Operations

    func SendSimpleSMS2(to: String, from: String, text: String, isflash: Bool) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendSimpleSMS2",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash)))
            ]
        )
    }
    
    func SendSimpleSMS(to: [String], from: String, text: String, isflash: Bool) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendSimpleSMS",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash)))
            ]
        )
    }


    func SendSms(to: [String], from: String, text: String, isflash: Bool, udh: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendSms",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("udh", .value(udh))
            ]
        )
    }
    
    
    func SendByBaseNumber(text: [String], to: String, bodyId: Int32) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendByBaseNumber",
            parameters: [
                ("to", .value(to)),
                ("text", .strings(text)),
                ("bodyId", .value(String(bodyId)))
            ]
        )
    }
    
    
    func SendByBaseNumber2(text: String, to: String, bodyId: Int32) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendByBaseNumber2",
            parameters: [
                ("to", .value(to)),
                ("text", .value(text)),
                ("bodyId", .value(String(bodyId)))
            ]
        )
        
    }
    
    
    func SendWithDomain(to: String, from: String, text: String, isflash: Bool, domain: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendWithDomain",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("domain", .value(domain))
            ]
        )
    }
    
    
    
    func getMessages(location: Int, from: String, index: Int, count: Int) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "getMessages",
            parameters: [
                ("from", .value(from)),
                ("index", .value(String(index))),
                ("count", .value(String(count))),
                ("location", .value(String(location)))
            ]
        )
    }
    
    
    
    func GetSmsPrice(irancellCount: Int, mtnCount: Int, from: String, text: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetSmsPrice",
            parameters: [
                ("from", .value(from)),
                ("text", .value(text)),
                ("irancellCount", .value(String(irancellCount))),
                ("mtnCount", .value(String(mtnCount)))
            ]
        )
    }
    
    
    
    func GetMultiDelivery2(recId: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetMultiDelivery2",
            parameters: [
                ("recId", .value(recId))
            ]
        )
    }
    
    
    
    func GetMultiDelivery(recId: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetMultiDelivery",
            parameters: [
                ("recId", .value(recId))
            ]
        )
    }
    
    
    
    func GetInboxCount(isRead: Bool) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetInboxCount",
            parameters: [
                ("isRead", .value(String(isRead)))
            ]
        )
    }
    
    
    
    func GetDelivery2(recId: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetDelivery2",
            parameters: [
                ("recId", .value(recId))
            ]
        )
    }
    
    
    
    func GetDelivery(recId: Int64) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetDelivery",
            parameters: [
                ("recId", .value(String(recId)))
            ]
        )
    }
    
    
    
    func GetDeliveries3(recIds: [String]) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetDeliveries3",
            parameters: [
                ("recIds", .strings(recIds))
            ]
        )
    }
    
    
    
    func GetDeliveries2(recId: String) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetDeliveries2",
            parameters: [
                ("recId", .value(recId))
            ]
        )
    }
    
    
    
    func GetDeliveries(recIds: [Int64]) async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetDeliveries",
            parameters: [
                ("recIds", .longs(recIds))
            ]
        )
    }
    
    
    
    func GetCredit() async throws -> String {
        
        try await invoke(
            endpoint: sendEndpoint,
            operation: "GetCredit",
            parameters: []
        )
    }
    
    
    
    // MARK: -Receive
    
    func RemoveMessages2(location: Int, msgIds: String) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "RemoveMessages2",
            parameters: [
                ("location", .value(String(location))),
                ("msgIds", .value(msgIds))
            ]
        )
    }
    
    //use Received or Sent or Removed or Deleted for location in the next method
    
    func RemoveMessages(location: String, msgIds: String) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "RemoveMessages",
            parameters: [
                ("location", .value(location)),
                ("msgIds", .value(msgIds))
            ]
        )
    }
    
    
    
    func GetUsersMessagesByDate(location: Int, from: String, index: Int, count: Int, dateFrom: Date, dateTo: Date) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetUsersMessagesByDate",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count))),
                ("dateFrom", .date(dateFrom)),
                ("dateTo", .date(dateTo))
            ]
        )
    }
    
    
    
    func GetOutBoxCount() async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetOutBoxCount",
            parameters: []
        )
    }
    
    
    
    func GetMessagesWithChangeIsRead(location: Int, from: String, index: Int, count: Int, isRead: Bool, changeIsRead: Bool) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesWithChangeIsRead",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count))),
                ("isRead", .value(String(isRead))),
                ("changeIsRead", .value(String(changeIsRead)))
            ]
        )
    }
    
    
    
    func GetMessagesReceptions(msgId: Int, fromRows: Int) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesReceptions",
            parameters: [
                ("msgId", .value(String(msgId))),
                ("fromRows", .value(String(fromRows)))
            ]
        )
    }
    
    
    
    func GetMessagesFilterByDate(location: Int, from: String, index: Int, count: Int, dateFrom: Date, dateTo: Date, isRead: Bool) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesFilterByDate",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count))),
                ("dateFrom", .date(dateFrom)),
                ("dateTo", .date(dateTo)),
                ("isRead", .value(String(isRead)))
            ]
        )
    }
    
    
    
    func GetMessagesByDate(location: Int, from: String, index: Int, count: Int, dateFrom: Date, dateTo: Date) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesByDate",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count))),
                ("dateFrom", .date(dateFrom)),
                ("dateTo", .date(dateTo))
            ]
        )
    }
    
    
    
    func GetMessagesAfterIDJson(location: Int, from: String, count: Int, msgId: Int) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesAfterIDJson",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("count", .value(String(count))),
                ("msgId", .value(String(msgId)))
            ]
        )
    }
    
    
    
    func GetMessagesAfterID(location: Int, from: String, count: Int, msgId: Int) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessagesAfterID",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("count", .value(String(count))),
                ("msgId", .value(String(msgId)))
            ]
        )
    }
    
    
    
    func GetMessages(location: Int, from: String, index: Int, count: Int) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessages",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count)))
            ]
        )
    }
    
    
    
    func GetMessageStr(location: Int, from: String, index: Int, count: Int) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "GetMessageStr",
            parameters: [
                ("from", .value(from)),
                ("location", .value(String(location))),
                ("index", .value(String(index))),
                ("count", .value(String(count)))
            ]
        )
    }
    
    func ChangeMessageIsRead(msgIds: String) async throws -> String {
        
        try await invoke(
            endpoint: receiveEndpoint,
            operation: "ChangeMessageIsRead",
            parameters: [
                ("msgIds", .value(msgIds))
            ]
        )
    }
    
    
    
    
    
    // MARK: -Users
    
    func AddPayment(name: String, family: String, bankName: String, code: String, amount: Double, cardNumber: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddPayment",
            parameters: [
                ("name", .value(name)),
                ("family", .value(family)),
                ("bankName", .value(bankName)),
                ("amount", .value(String(amount))),
                ("code", .value(code)),
                ("cardNumber", .value(cardNumber))
            ]
        )
    }
    
    func AddUser(productId: Int, descriptions: String, mobileNumber: String, emailAddress: String, nationalCode: String, name: String, family: String, corporation: String, phone: String, fax: String, address: String, postalCode: String, certificateNumber: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddUser",
            parameters: [
                ("descriptions", .value(descriptions)),
                ("mobileNumber", .value(mobileNumber)),
                ("emailAddress", .value(emailAddress)),
                ("nationalCode", .value(nationalCode)),
                ("name", .value(name)),
                ("family", .value(family)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("certificateNumber", .value(certificateNumber)),
                ("productId", .value(String(productId)))
            ]
        )
    }
    
    func AddUserComplete(productId: Int, descriptions: String, mobileNumber: String, emailAddress: String, nationalCode: String, name: String, family: String, corporation: String, phone: String, fax: String, address: String, postalCode: String, certificateNumber: String, country: Int, province: Int, city: Int, howFindUs: String, commercialCode: String, saleId: String, recommanderId: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddUserComplete",
            parameters: [
                ("descriptions", .value(descriptions)),
                ("mobileNumber", .value(mobileNumber)),
                ("emailAddress", .value(emailAddress)),
                ("nationalCode", .value(nationalCode)),
                ("name", .value(name)),
                ("family", .value(family)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("certificateNumber", .value(certificateNumber)),
                ("country", .value(String(country))),
                ("province", .value(String(province))),
                ("city", .value(String(city))),
                ("howFindUs", .value(howFindUs)),
                ("commercialCode", .value(commercialCode)),
                ("saleId", .value(saleId)),
                ("recommanderId", .value(recommanderId)),
                ("productId", .value(String(productId)))
            ]
        )
    }
    
    func AddUserWithLocation(productId: Int, descriptions: String, mobileNumber: String, emailAddress: String, nationalCode: String, name: String, family: String, corporation: String, phone: String, fax: String, address: String, postalCode: String, certificateNumber: String, country: Int, province: Int, city: Int) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddUserWithLocation",
            parameters: [
                ("descriptions", .value(descriptions)),
                ("mobileNumber", .value(mobileNumber)),
                ("emailAddress", .value(emailAddress)),
                ("nationalCode", .value(nationalCode)),
                ("name", .value(name)),
                ("family", .value(family)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("certificateNumber", .value(certificateNumber)),
                ("country", .value(String(country))),
                ("province", .value(String(province))),
                ("city", .value(String(city))),
                ("productId", .value(String(productId)))
            ]
        )
    }
    
    func AddUserWithMobileNumber(productId: Int, mobileNumber: String, firstName: String, lastName: String, email: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddUserWithMobileNumber",
            parameters: [
                ("mobileNumber", .value(mobileNumber)),
                ("firstName", .value(firstName)),
                ("lastName", .value(lastName)),
                ("email", .value(email)),
                ("productId", .value(String(productId)))
            ]
        )
    }
    
    func AddUserWithUserNameAndPass(targetUserName: String, targetUserPassword: String, productId: Int, descriptions: String, mobileNumber: String, emailAddress: String, nationalCode: String, name: String, family: String, corporation: String, phone: String, fax: String, address: String, postalCode: String, certificateNumber: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AddUserWithUserNameAndPass",
            parameters: [
                ("targetUserName", .value(targetUserName)),
                ("targetUserPassword", .value(targetUserPassword)),
                ("descriptions", .value(descriptions)),
                ("mobileNumber", .value(mobileNumber)),
                ("emailAddress", .value(emailAddress)),
                ("nationalCode", .value(nationalCode)),
                ("name", .value(name)),
                ("family", .value(family)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("certificateNumber", .value(certificateNumber)),
                ("productId", .value(String(productId)))
            ]
        )
    }
    
    func AuthenticateUser() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "AuthenticateUser",
            parameters: []
        )
    }
    
    func ChangeUserCredit(amount: Double, description: String, targetUsername: String, GetTax: Bool) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "ChangeUserCredit",
            parameters: [
                ("description", .value(description)),
                ("targetUsername", .value(targetUsername)),
                ("amount", .value(String(amount))),
                ("GetTax", .value(String(GetTax)))
            ]
        )
    }
    
    func ChangeUserCredit2(amount: String, description: String, targetUsername: String, GetTax: Bool) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "ChangeUserCredit2",
            parameters: [
                ("description", .value(description)),
                ("targetUsername", .value(targetUsername)),
                ("amount", .value(amount)),
                ("GetTax", .value(String(GetTax)))
            ]
        )
    }
    
    func ChangeUserCreditBySeccondPass(seccondPassword: String, amount: Double, description: String, targetUsername: String, GetTax: Bool) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "ChangeUserCreditBySeccondPass",
            parameters: [
                ("seccondPassword", .value(seccondPassword)),
                ("amount", .value(String(amount))),
                ("GetTax", .value(String(GetTax))),
                ("description", .value(description)),
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func DeductUserCredit(amount: Double, description: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "DeductUserCredit",
            parameters: [
                ("description", .value(description)),
                ("amount", .value(String(amount)))
            ]
        )
    }
    
    func ForgotPassword(mobileNumber: String, emailAddress: String, targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "ForgotPassword",
            parameters: [
                ("mobileNumber", .value(mobileNumber)),
                ("emailAddress", .value(emailAddress)),
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetCities(provinceId: Int) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetCities",
            parameters: [
                ("provinceId", .value(String(provinceId)))
            ]
        )
    }
    
    func GetEnExpireDate() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetEnExpireDate",
            parameters: []
        )
    }
    
    func GetExpireDate() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetExpireDate",
            parameters: []
        )
    }
    
    func GetProvinces() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetProvinces",
            parameters: []
        )
    }
    
    func GetUserBasePrice(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserBasePrice",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetUserByUserID(pass: String, userId: Int) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserByUserID",
            parameters: [
                ("pass", .value(pass)),
                ("userId", .value(String(userId)))
            ]
        )
    }
    
    func GetUserCredit(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserCredit",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetUserCreditBySecondPass(secondPassword: String, targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserCreditBySecondPass",
            parameters: [
                ("secondPassword", .value(secondPassword)),
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetUserDetails(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserDetails",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetUserIsExist(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserIsExist",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func GetUserNumbers() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserNumbers",
            parameters: []
        )
    }
    
    func GetUserTransactions(targetUsername: String, creditType: String, dateFrom: Date, dateTo: Date, keyword: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserTransactions",
            parameters: [
                ("targetUsername", .value(targetUsername)),
                ("creditType", .value(creditType)),
                ("dateFrom", .date(dateFrom)),
                ("dateTo", .date(dateTo)),
                ("keyword", .value(keyword))
            ]
        )
    }
    
    func GetUserWallet() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserWallet",
            parameters: []
        )
    }
    
    func GetUserWalletTransaction(dateFrom: Date, dateTo: Date, count: Int, startIndex: Int, payType: String, PayLoc: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserWalletTransaction",
            parameters: [
                ("payType", .value(payType)),
                ("PayLoc", .value(PayLoc)),
                ("dateFrom", .date(dateFrom)),
                ("dateTo", .date(dateTo)),
                ("count", .value(String(count))),
                ("startIndex", .value(String(startIndex)))
            ]
        )
    }
    
    func GetUsers() async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUsers",
            parameters: []
        )
    }
    
    func HasFilter(text: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "HasFilter",
            parameters: [
                ("text", .value(text))
            ]
        )
    }
    
    func RemoveUser(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "RemoveUser",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    func RevivalUser(targetUsername: String) async throws -> String {
        
        try await invoke(
            endpoint: usersEndpoint,
            operation: "RevivalUser",
            parameters: [
                ("targetUsername", .value(targetUsername))
            ]
        )
    }
    
    // MARK: -Contact
    
    func AddContact(groupIds: String, firstname: String, lastname: String, nickname: String, corporation: String, mobilenumber: String, phone: String, fax: String, birthdate: Date, email: String, gender: UInt8, province: Int, city: Int, address: String, postalCode: String, additionaldate: Date, additionaltext: String, descriptions: String) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "AddContact",
            parameters: [
                ("firstname", .value(firstname)),
                ("lastname", .value(lastname)),
                ("nickname", .value(nickname)),
                ("corporation", .value(corporation)),
                ("mobilenumber", .value(mobilenumber)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("birthdate", .date(birthdate)),
                ("email", .value(email)),
                ("gender", .value(String(gender))),
                ("province", .value(String(province))),
                ("city", .value(String(city))),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("additionaldate", .date(additionaldate)),
                ("additionaltext", .value(additionaltext)),
                ("descriptions", .value(descriptions)),
                ("groupIds", .value(groupIds))
            ]
        )
    }
    
    func AddContactEvents(contactId: Int, eventName: String, eventType: UInt8, eventDate: Date) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "AddContactEvents",
            parameters: [
                ("eventName", .value(eventName)),
                ("contactId", .value(String(contactId))),
                ("eventType", .value(String(eventType))),
                ("eventDate", .date(eventDate))
            ]
        )
    }
    
    func AddGroup(groupName: String, Descriptions: String, showToChilds: Bool) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "AddGroup",
            parameters: [
                ("groupName", .value(groupName)),
                ("Descriptions", .value(Descriptions)),
                ("showToChilds", .value(String(showToChilds)))
            ]
        )
    }
    
    func ChangeContact(contactId: Int, mobilenumber: String, firstname: String, lastname: String, nickname: String, corporation: String, phone: String, fax: String, email: String, gender: UInt8, province: Int, city: Int, address: String, postalCode: String, additionaltext: String, descriptions: String, contactStatus: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "ChangeContact",
            parameters: [
                ("mobilenumber", .value(mobilenumber)),
                ("firstname", .value(firstname)),
                ("lastname", .value(lastname)),
                ("nickname", .value(nickname)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("email", .value(email)),
                ("gender", .value(String(gender))),
                ("province", .value(String(province))),
                ("city", .value(String(city))),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("additionaltext", .value(additionaltext)),
                ("descriptions", .value(descriptions)),
                ("contactStatus", .value(String(contactStatus))),
                ("contactId", .value(String(contactId)))
            ]
        )
    }
    
    func ChangeGroup(groupId: Int, groupName: String, Descriptions: String, showToChilds: Bool, groupStatus: UInt8) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "ChangeGroup",
            parameters: [
                ("Descriptions", .value(Descriptions)),
                ("groupName", .value(groupName)),
                ("groupId", .value(String(groupId))),
                ("showToChilds", .value(String(showToChilds))),
                ("groupStatus", .value(String(groupStatus)))
            ]
        )
    }
    
    func CheckMobileExistInContact(mobileNumber: String) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "CheckMobileExistInContact",
            parameters: [
                ("mobileNumber", .value(mobileNumber))
            ]
        )
    }
    
    func GetContactEvents(contactId: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "GetContactEvents",
            parameters: [
                ("contactId", .value(String(contactId)))
            ]
        )
    }
    
    func GetContacts(groupId: Int, keyword: String, from: Int, count: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "GetContacts",
            parameters: [
                ("keyword", .value(keyword)),
                ("groupId", .value(String(groupId))),
                ("from", .value(String(from))),
                ("count", .value(String(count)))
            ]
        )
    }
    
    func GetContactsByID(contactId: Int, status: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "GetContactsByID",
            parameters: [
                ("contactId", .value(String(contactId))),
                ("status", .value(String(status)))
            ]
        )
    }
    
    func GetGroups() async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "GetGroups",
            parameters: []
        )
    }
    
    func MergeGroups(originGroupId: Int, destinationGroupId: Int, deleteOriginGroup: Bool) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "MergeGroups",
            parameters: [
                ("originGroupId", .value(String(originGroupId))),
                ("destinationGroupId", .value(String(destinationGroupId))),
                ("deleteOriginGroup", .value(String(deleteOriginGroup)))
            ]
        )
    }
    
    func RemoveContact(mobilenumber: String) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "RemoveContact",
            parameters: [
                ("mobilenumber", .value(mobilenumber))
            ]
        )
    }
    
    func RemoveContactByContactID(contactId: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "RemoveContactByContactID",
            parameters: [
                ("contactId", .value(String(contactId)))
            ]
        )
    }
    
    func RemoveGroup(groupId: Int) async throws -> String {
        
        try await invoke(
            endpoint: contactsEndpoint,
            operation: "RemoveGroup",
            parameters: [
                ("groupId", .value(String(groupId)))
            ]
        )
    }
    
    
    
    // MARK: Actions
    
    func AddBranch(branchName: String, owner: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "AddBranch",
            parameters: [
                ("branchName", .value(branchName)),
                ("owner", .value(String(owner)))
            ]
        )
    }
    
    func AddBulk(from: String, branch: Int, bulkType: UInt8, title: String, message: String, rangeFrom: String, rangeTo: String, DateToSend: Date, requestCount: Int, rowFrom: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "AddBulk",
            parameters: [
                ("from", .value(from)),
                ("title", .value(title)),
                ("bulkType", .value(String(bulkType))),
                ("branch", .value(String(branch))),
                ("message", .value(message)),
                ("rangeFrom", .value(rangeFrom)),
                ("rangeTo", .value(rangeTo)),
                ("DateToSend", .date(DateToSend)),
                ("requestCount", .value(String(requestCount))),
                ("rowFrom", .value(String(rowFrom)))
            ]
        )
    }
    
    func AddBulk2(from: String, branch: Int, bulkType: UInt8, title: String, message: String, rangeFrom: String, rangeTo: String, DateToSend: String, requestCount: Int, rowFrom: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "AddBulk2",
            parameters: [
                ("from", .value(from)),
                ("title", .value(title)),
                ("bulkType", .value(String(bulkType))),
                ("branch", .value(String(branch))),
                ("message", .value(message)),
                ("rangeFrom", .value(rangeFrom)),
                ("rangeTo", .value(rangeTo)),
                ("DateToSend", .value(DateToSend)),
                ("requestCount", .value(String(requestCount))),
                ("rowFrom", .value(String(rowFrom)))
            ]
        )
    }
    
    func AddNewBulk(from: String, branch: Int, bulkType: UInt8, title: String, message: String, rangeFrom: String, rangeTo: String, DateToSend: Date, requestCount: Int, rowFrom: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "AddNewBulk",
            parameters: [
                ("from", .value(from)),
                ("title", .value(title)),
                ("bulkType", .value(String(bulkType))),
                ("branch", .value(String(branch))),
                ("message", .value(message)),
                ("rangeFrom", .value(rangeFrom)),
                ("rangeTo", .value(rangeTo)),
                ("DateToSend", .date(DateToSend)),
                ("requestCount", .value(String(requestCount))),
                ("rowFrom", .value(String(rowFrom)))
            ]
        )
    }
    
    func AddNumber(branchId: Int, mobileNumbers: [String]) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "AddNumber",
            parameters: [
                ("mobileNumbers", .strings(mobileNumbers)),
                ("branchId", .value(String(branchId)))
            ]
        )
    }
    
    func GetBranchs(owner: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetBranchs",
            parameters: [
                ("owner", .value(String(owner)))
            ]
        )
    }
    
    func GetBulk() async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetBulk",
            parameters: []
        )
    }
    
    func GetBulkCount(branch: Int, rangeFrom: String, rangeTo: String) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetBulkCount",
            parameters: [
                ("rangeTo", .value(rangeTo)),
                ("rangeFrom", .value(rangeFrom)),
                ("branch", .value(String(branch)))
            ]
        )
    }
    
    func GetBulkReceptions(bulkId: Int, fromRows: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetBulkReceptions",
            parameters: [
                ("bulkId", .value(String(bulkId))),
                ("fromRows", .value(String(fromRows)))
            ]
        )
    }
    
    func GetBulkStatus(bulkId: Int, sent: Int, failed: Int, status: UInt8) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetBulkStatus",
            parameters: [
                ("bulkId", .value(String(bulkId))),
                ("sent", .value(String(sent))),
                ("failed", .value(String(failed))),
                ("status", .value(String(status))),
            ]
        )
    }
    
    func GetMessagesReceptions2(msgId: Int64, fromRows: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetMessagesReceptions2",
            parameters: [
                ("msgId", .value(String(msgId))),
                ("fromRows", .value(String(fromRows)))
            ]
        )
    }
    
    func GetMobileCount(branch: Int, rangeFrom: String, rangeTo: String) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetMobileCount",
            parameters: [
                ("rangeFrom", .value(rangeFrom)),
                ("rangeTo", .value(rangeTo)),
                ("branch", .value(String(branch)))
            ]
        )
    }
    
    func GetSendBulk() async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetSendBulk",
            parameters: []
        )
    }
    
    func GetTodaySent() async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetTodaySent",
            parameters: []
        )
    }
    
    func GetTotalSent() async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetTotalSent",
            parameters: []
        )
    }
    
    func RemoveBranch(branchId: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "RemoveBranch",
            parameters: [
                ("branchId", .value(String(branchId)))
            ]
        )
    }
    
    func RemoveBulk(bulkId: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "RemoveBulk",
            parameters: [
                ("bulkId", .value(String(bulkId)))
            ]
        )
    }
    
    func SendMultipleSMS(to: [String], from: String, text: [String], isflash: Bool, udh: String) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "SendMultipleSMS",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .strings(text)),
                ("isflash", .value(String(isflash))),
                ("udh", .value(udh))
            ]
        )
    }
    
    func SendMultipleSMS2(to: [String], from: [String], text: [String], isflash: Bool, udh: String) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "SendMultipleSMS2",
            parameters: [
                ("to", .strings(to)),
                ("from", .strings(from)),
                ("text", .strings(text)),
                ("isflash", .value(String(isflash))),
                ("udh", .value(udh))
            ]
        )
    }
    
    func UpdateBulkDelivery(bulkId: Int) async throws -> String {
        
        try await invoke(
            endpoint: actionsEndpoint,
            operation: "UpdateBulkDelivery",
            parameters: [
                ("bulkId", .value(String(bulkId)))
            ]
        )
    }
    
    
    
    //Schedule API Operations
    
    func AddMultipleSchedule(to: [String], from: String, text: [String], isflash: Bool, scheduleDateTime: [Date], period: String) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "AddMultipleSchedule",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .strings(text)),
                ("isflash", .value(String(isflash))),
                ("period", .value(period)),
                ("scheduleDateTime", .dates(scheduleDateTime))
            ]
        )
    }
    
    func AddNewUsance(to: String, from: String, text: String, isflash: Bool, scheduleStartDateTime: Date, countrepeat: Int, scheduleEndDateTime: Date, periodType: String) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "AddNewUsance",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("scheduleStartDateTime", .date(scheduleStartDateTime)),
                ("countrepeat", .value(String(countrepeat))),
                ("scheduleEndDateTime", .date(scheduleEndDateTime)),
                ("periodType", .value(periodType))
            ]
        )
    }
    
    func AddSchedule(to: String, from: String, text: String, isflash: Bool, scheduleDateTime: Date, period: String) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "AddSchedule",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("scheduleDateTime", .date(scheduleDateTime)),
                ("period", .value(period))
            ]
        )
    }
    
    func AddUsance(to: String, from: String, text: String, isflash: Bool, scheduleStartDateTime: Date, repeatAfterDays: Int, scheduleEndDateTime: Date) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "AddUsance",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("scheduleStartDateTime", .date(scheduleStartDateTime)),
                ("repeatAfterDays", .value(String(repeatAfterDays))),
                ("scheduleEndDateTime", .date(scheduleEndDateTime))
            ]
        )
    }
    
    func GetScheduleStatus(scheduleId: Int) async throws -> String {

        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "GetScheduleStatus",
            parameters: [
                ("scheduleId", .value(String(scheduleId)))
            ]
        )
    }
    
    func RemoveSchedule(scheduleId: Int) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "RemoveSchedule",
            parameters: [
                ("scheduleId", .value(String(scheduleId)))
            ]
        )
    }
    
    func RemoveScheduleList(scheduleIdList: [Int]) async throws -> String {
        
        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "RemoveScheduleList",
            parameters: [
                ("scheduleIdList", .ints(scheduleIdList))
            ]
        )
    }
    
    // MARK: -Voice
    
    func GetSendSMSWithSpeechTextStatus(recId: Int) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "GetSendSMSWithSpeechTextStatus",
            parameters: [
                ("recId", .value(String(recId)))
            ]
        )
    }
    
    func SendBulkSpeechText(title: String, body: String, receivers: String, DateToSend: String, repeatCount: Int) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendBulkSpeechText",
            parameters: [
                ("title", .value(title)),
                ("body", .value(body)),
                ("receivers", .value(receivers)),
                ("repeatCount", .value(String(repeatCount))),
                ("DateToSend", .value(DateToSend))
            ]
        )
    }
    
    func SendBulkVoiceSMS(title: String, voiceFileId: Int, receivers: String, DateToSend: String, repeatCount: Int) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendBulkVoiceSMS",
            parameters: [
                ("title", .value(title)),
                ("receivers", .value(receivers)),
                ("DateToSend", .value(DateToSend)),
                ("voiceFileId", .value(String(voiceFileId))),
                ("repeatCount", .value(String(repeatCount)))
            ]
        )
    }
    
    
    func SendSMSWithSpeechText(smsBody: String, speechBody: String, from: String, to: String) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendSMSWithSpeechText",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("smsBody", .value(smsBody)),
                ("speechBody", .value(speechBody))
            ]
        )
    } 
    
    func SendSMSWithSpeechTextBySchduleDate(smsBody: String, speechBody: String, from: String, to: String, scheduleDate: Date) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendSMSWithSpeechTextBySchduleDate",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("smsBody", .value(smsBody)),
                ("speechBody", .value(speechBody)),
                ("scheduleDate", .date(scheduleDate))
            ]
        )
    }  
    
    func UploadVoiceFile(title: String, base64StringFile: String) async throws -> String {
        
        try await invoke(
            endpoint: voiceEndpoint,
            operation: "UploadVoiceFile",
            parameters: [
                ("title", .value(title)),
                ("base64StringFile", .value(base64StringFile))
            ]
        )
    } 


    // MARK: - v2
    func SendSms2(to: [String], from: String, message: String, isFlash: Bool, udh: String = ""
        ) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendSms2",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .value(message)),
                ("isflash", .value(String(isFlash))),
                ("udh", .value(udh))
            ]
        )
    }

    func SendByBaseNumber3(text: String, to: String
    ) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendByBaseNumber3",
            parameters: [
                ("text", .value(text)),
                ("to", .value(to))
            ]
        )
    }

    func SendByBaseNumber4(text: String, to: String, bodyId: Int, smsPrice: Double
    ) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendByBaseNumber4",
            parameters: [
                ("text", .value(text)),
                ("to", .value(to)),
                ("bodyId", .value(String(bodyId))),
                ("smsPrice", .value(String(smsPrice)))
            ]
        )
    }

    func SendOtp2(to: String, from: String, code: String
    ) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendOtp2",
            parameters: [
                ("to", .value(to)),
                ("from", .value(from)),
                ("code", .value(code))
            ]
        )
    }

    func SendSms2(to: [String], from: String, text: String, isflash: Bool, udh: String
    ) async throws -> String {

        try await invoke(
            endpoint: sendEndpoint,
            operation: "SendSms2",
            parameters: [
                ("to", .strings(to)),
                ("from", .value(from)),
                ("text", .value(text)),
                ("isflash", .value(String(isflash))),
                ("udh", .value(udh))
            ]
        )
    }

    func AddContact2(groupIds: String, firstname: String, lastname: String, gender: Int, corporation: String, mobilenumber: String
    ) async throws -> String {

        try await invoke(
            endpoint: contactsEndpoint,
            operation: "AddContact2",
            parameters: [
                ("groupIds", .value(groupIds)),
                ("firstname", .value(firstname)),
                ("lastname", .value(lastname)),
                ("gender", .value(String(gender))),
                ("corporation", .value(corporation)),
                ("mobilenumber", .value(mobilenumber))
            ]
        )
    }

    func ChangeContact2(
        contactId: Int,
        mobilenumber: String,
        firstname: String,
        lastname: String,
        nickname: String,
        corporation: String,
        phone: String,
        fax: String,
        email: String,
        gender: Int,
        province: Int,
        city: Int,
        address: String,
        postalCode: String,
        additionaltext: String,
        descriptions: String,
        contactStatus: Int,
        birthdate: Date
    ) async throws -> String {

        try await invoke(
            endpoint: contactsEndpoint,
            operation: "ChangeContact2",
            parameters: [
                ("contactId", .value(String(contactId))),
                ("mobilenumber", .value(mobilenumber)),
                ("firstname", .value(firstname)),
                ("lastname", .value(lastname)),
                ("nickname", .value(nickname)),
                ("corporation", .value(corporation)),
                ("phone", .value(phone)),
                ("fax", .value(fax)),
                ("email", .value(email)),
                ("gender", .value(String(gender))),
                ("province", .value(String(province))),
                ("city", .value(String(city))),
                ("address", .value(address)),
                ("postalCode", .value(postalCode)),
                ("additionaltext", .value(additionaltext)),
                ("descriptions", .value(descriptions)),
                ("contactStatus", .value(String(contactStatus))),
                ("birthdate", .date(birthdate)),
            ]
        )
    }

    func ChangeGroup(groupId: Int, groupName: String, Descriptions: String, showToChilds: Bool, groupStatus: Int
    ) async throws -> String {

        try await invoke(
            endpoint: contactsEndpoint,
            operation: "ChangeGroup",
            parameters: [
                ("groupName", .value(groupName)),
                ("Descriptions", .value(Descriptions)),
                ("groupId", .value(String(groupId))),
                ("showToChilds", .value(String(showToChilds))),
                ("groupStatus", .value(String(groupStatus)))
            ]
        )
    }

    func RemoveContact2(contactId: Int, groupId: Int
    ) async throws -> String {

        try await invoke(
            endpoint: contactsEndpoint,
            operation: "RemoveContact2",
            parameters: [
                ("contactId", .value(String(contactId))),
                ("groupId", .value(String(groupId)))
            ]
        )
    }

    func GetMultipleSMS3Deliveries(ids: [Int64]
    ) async throws -> String {

        try await invoke(
            endpoint: actionsEndpoint,
            operation: "GetMultipleSMS3Deliveries",
            parameters: [
                ("Id", .longs(ids))
            ]
        )
    }

    func AddScheduleSendByBaseNumber2(text: String, to: String, bodyId: Int, scheduleDate: Date
    ) async throws -> String {

        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "AddScheduleSendByBaseNumber2",
            parameters: [
                ("text", .value(text)),
                ("to", .value(to)),
                ("bodyId", .value(String(bodyId))),
                ("scheduleDate", .date(scheduleDate))
            ]
        )
    }

    func GetScheduleDetails(scheduleId: Int
    ) async throws -> String {

        try await invoke(
            endpoint: scheduleEndpoint,
            operation: "GetScheduleDetails",
            parameters: [
                ("scheduleId", .value(String(scheduleId)))
            ]
        )
    }

    func GetSendSpeechTextStatus(recId: Int64
    ) async throws -> String {

        try await invoke(
            endpoint: voiceEndpoint,
            operation: "GetSendSpeechTextStatus",
            parameters: [
                ("recId", .value(String(recId)))
            ]
        )
    }

    func GetSendSpeechTextStatuses(recIds: [Int64]
    ) async throws -> String {

        try await invoke(
            endpoint: voiceEndpoint,
            operation: "GetSendSpeechTextStatuses",
            parameters: [
                ("recIds", .longs(recIds))
            ]
        )
    }

    func SendBulkSpeechText(title: String, body: String, receivers: String, DateToSend: String, RepeatCount: Int
    ) async throws -> String {

        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendBulkSpeechText",
            parameters: [
                ("title", .value(title)),
                ("body", .value(body)),
                ("receivers", .value(receivers)),
                ("DateToSend", .value(DateToSend)),
                ("RepeatCount", .value(String(RepeatCount)))
            ]
        )
    }

    func SendSpeechText(text: String, to: String
    ) async throws -> String {

        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendSpeechText",
            parameters: [
                ("text", .value(text)),
                ("to", .value(to))
            ]
        )
    }

    func SendVoiceOtp(to: String, code: String
    ) async throws -> String {

        try await invoke(
            endpoint: voiceEndpoint,
            operation: "SendVoiceOtp",
            parameters: [
                ("code", .value(code)),
                ("to", .value(to))
            ]
        )
    }

    func AddNumberBulk(from: String, title: String, message: String, receivers: String, DateToSend: String
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "AddNumberBulk",
            parameters: [
                ("from", .value(from)),
                ("title", .value(title)),
                ("message", .value(message)),
                ("receivers", .value(receivers)),
                ("DateToSend", .value(DateToSend))
            ]
        )
    }

    func AddNumberBulk2(from: String, body: String, to: [String]
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "AddNumberBulk2",
            parameters: [
                ("from", .value(from)),
                ("body", .value(body)),
                ("to", .strings(to))
            ]
        )
    }

    func GetBulkDeliveries(recIds: [Int64]
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "GetBulkDeliveries",
            parameters: [
                ("recIds", .longs(recIds))
            ]
        )
    }

    func GetBulkDeliveries2(recId: String
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "GetBulkDeliveries2",
            parameters: [
                ("recId", .value(recId))
            ]
        )
    }

    func GetBulkDetails(bulkdId: Int
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "GetBulkDetails",
            parameters: [
                ("bulkdId", .value(String(bulkdId)))
            ]
        )
    }

    func SendSmsToContact(title: String, from: String, groupId: String, dateToSend: String
    ) async throws -> String {

        try await invoke(
            endpoint: newBulksEndpoint,
            operation: "SendSmsToContact",
            parameters: [
                ("title", .value(title)),
                ("from", .value(from)),
                ("groupId", .value(groupId)),
                ("dateToSend", .value(dateToSend))
            ]
        )
    }

    func GetSmartSMSDeliveries(ids: [Int64]
    ) async throws -> String {

        try await invoke(
            endpoint: smartSmsEndpoint,
            operation: "GetSmartSMSDeliveries",
            parameters: [
                ("Id", .longs(ids))
            ]
        )
    }

    func GetSmartSMSDetails(id: Int64
    ) async throws -> String {

        try await invoke(
            endpoint: smartSmsEndpoint,
            operation: "GetSmartSMSDetails",
            parameters: [
                ("Id", .value(String(id)))
            ]
        )
    }

    func SendMultipleSmartSMS(to: [String], text: [String], from: String, fromSupportOne: String, fromSupportTwo: String
    ) async throws -> String {

        try await invoke(
            endpoint: smartSmsEndpoint,
            operation: "SendMultipleSmartSMS",
            parameters: [
                ("to", .strings(to)),
                ("text", .strings(text)),
                ("from", .value(from)),
                ("fromSupportOne", .value(fromSupportOne)),
                ("fromSupportTwo", .value(fromSupportTwo))
            ]
        )
    }

    func SendSmartSMS(to: String, text: String, from: String, fromSupportOne: String, fromSupportTwo: String
    ) async throws -> String {

        try await invoke(
            endpoint: smartSmsEndpoint,
            operation: "SendSmartSMS",
            parameters: [
                ("to", .value(to)),
                ("text", .value(text)),
                ("from", .value(from)),
                ("fromSupportOne", .value(fromSupportOne)),
                ("fromSupportTwo", .value(fromSupportTwo))
            ]
        )
    }

    func AddBlackList(number: String, type: Int
    ) async throws -> String {

        try await invoke(
            endpoint: blackListEndpoint,
            operation: "AddBlackList",
            parameters: [
                ("number", .value(number)),
                ("type", .value(String(type)))
            ]
        )
    }

    func AddMobile(listId: Int, type: Int, mobileNumbers: [String], addBySms: Bool
    ) async throws -> String {

        try await invoke(
            endpoint: blackListEndpoint,
            operation: "AddMobile",
            parameters: [
                ("listId", .value(String(listId))),
                ("type", .value(String(type))),
                ("mobileNumbers", .strings(mobileNumbers)),
                ("addBySms", .value(String(addBySms)))
            ]
        )
    }

    func GetBlackLists(
    ) async throws -> String {

        try await invoke(
            endpoint: blackListEndpoint,
            operation: "GetBlackLists",
            parameters: []
        )
    }

    func GetUserCredit2(
    ) async throws -> String {

        try await invoke(
            endpoint: usersEndpoint,
            operation: "GetUserCredit2",
            parameters: []
        )
    }

    
}

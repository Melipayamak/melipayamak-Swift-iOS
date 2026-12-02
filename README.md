# melipayamak Swift iOS

![Swift](https://img.shields.io/badge/Swift-5.5%2B-FA7343?logo=swift&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-Desktop-000000?logo=apple&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![SwiftUI](https://img.shields.io/badge/SwiftUI-supported-007AFF?logo=swift&logoColor=white)
![Status](https://img.shields.io/badge/Status-Stable-brightgreen)


### معرفی وب سرویس ملی پیامک
ملی پیامک یک وب سرویس کامل برای ارسال و دریافت پیامک و پیامک صوتی و مدیریت کامل خدمات دیگر است که براحتی میتوانید از آن استفاده کنید.

<hr>

### نصب

قبل از نصب نیاز به ثبت نام در سایت ملی پیامک دارید.

[**ثبت نام به همراه دریافت 200 پیامک هدیه جهت تست وبسرویس**](http://www.melipayamak.com/)

### پیش نمایش
<!-- ![app-demo](assets/app-demo.png) -->
<p align="center">
  <img src="assets/app-demo.png" alt="Project Demo" width="200">
</p>
  
#### نحوه استفاده

نمونه کد برای ارسال پیامک



```swift
let username: String = "username"
let password: String = "password"
let from: String = "5000..."
let to: String = "09123456789"
let text: String = "تست وب سرویس ملی پیامک"
let isFlash: Bool = false
let soapClient = SoapClient(user: username, pass: password)
soapClient.SendSimpleSMS2(to: to, from: from, msg: text, isFlash: isFlash)
//یا برای ارسال به مجموعه ای از مخاطبین
soapClient.SendSimpleSMS(array: [to1, to2], from: from, msg: text, isFlash: isFlash)
```


از آنجا که وب سرویس ملی پیامک تنها محدود به ارسال پیامک نیست شما از طریق زیر میتوانید به وب سرویس ها دسترسی کامل داشته باشید:


```swift
let restClient = RestClient(user: username, pass: password)
let soapClient = SoapClient(user: username, pass: password)
```
  
#### تفاوت های وب سرویس پیامک rest و soap

از آنجا که ملی پیامک وب سرویس کاملی رو در اختیار توسعه دهندگان میگزارد برای راحتی کار با وب سرویس پیامک علاوه بر وب سرویس اصلی soap وب سرویس rest رو هم در اختیار توسعه دهندگان گزاشته شده تا راحتتر بتوانند با وب سرویس کار کنند. تفاوت اصلی این دو در تعداد متد هاییست که میتوانید با آن کار کنید. برای کار های پایه میتوان از وب سرویس rest استفاده کرد برای دسترسی بیشتر و استفاده پیشرفته تر نیز باید از وب سرویس باید از وب سرویس soap استفاده کرد. جهت مطالعه بیشتر وب سرویس ها به قسمت وب سرویس پنل خود مراجعه کنید.

<hr/>


###  اطلاعات بیشتر

برای مطالعه بیشتر و دریافت راهنمای وب سرویس ها و آشنایی با پارامتر های ورودی و خروجی وب سرویس به صفحه معرفی
[وب سرویس ملی پیامک](https://github.com/Melipayamak/Webservices)
مراجعه نمایید .


<hr/>


### وب سرویس پیامک

متدهای وب سرویس:


#### ارسال

```swift
restClient.Send(to: to, from: from, msg: text, isFlash: isFlash)
soapClient.SendSimpleSMS(array: [to1, to2], from: from, msg: text, isFlash: isFlash)
```

در آرگومان سوم روش soap میتوانید از هر تعداد مخاطب به عنوان آرایه استفاده کنید

#### ارسال از خط خدماتی اشتراکی

```swift
restClient.SendByBaseNumber(text: text, to: to, bodyId: bodyId)
soapClient.SendByBaseNumber2(text: text, to: to, bodyId: bodyId)
```

#### دریافت وضعیت ارسال
```swift
restClient.GetDelivery(id: recId)
soapClient.GetDelivery(id: recId)
soapClient.GetDeliveries(array: [id1, id2])
```

#### لیست پیامک ها

```swift
restClient.GetMessages(loc: location, indx: index, cnt: count, from: from)
soapClient.getMessages(loc: location, from: from, indx: index, cnt: count)
// جهت دریافت به صورت رشته ای
soapClient.GetMessagesByDate(loc: location, from: from, indx: index, cnt: count, dfrom: dateFrom, dto: dateTo)
//جهت دریافت بر اساس تاریخ
soapClient.GetUsersMessagesByDate(loc: location, from: from, indx: index, cnt: count, dfrom: dateFrom, dto: dateTo)
// جهت دریافت پیام های کاربران بر اساس تاریخ 
```

#### موجودی
```swift
restClient.GetCredit()
soapClient.GetCredit()
```

#### تعرفه پایه / دریافت قیمت قبل از ارسال
```swift
restClient.GetBasePrice()
soapClient.GetSmsPrice(irancellCnt: irancellCount, mtnCnt: mtnCount, from: from, msg: text)
```
#### لیست شماره اختصاصی
```swift
soapClient.GetUserNumbers()
```

#### بررسی تعداد پیامک های دریافتی
```swift
soapClient.GetInboxCount(isRead: isRead)
//پیش فرض خوانده نشده 
```

#### ارسال پیامک پیشرفته
```swift
soapClient.SendSms(arrayOfTo: [to1, to2], from: from, msg: text, isFlash: isflash, uhd: udh, arrayOfRecId: [id1, id2], arrayOfStatus: [st1, st2])
```

#### مشاهده مشخصات پیام
```swift
soapClient.GetMessagesReceptions(msgId: msgId, fromRows: fromRows)
```


#### حذف پیام دریافتی
```swift
soapClient.RemoveMessages2(loc: location, msgIds: msgIds)
```


#### ارسال زماندار
```swift
soapClient.AddSchedule(to: to, from: from, msg: text, isFlash: isflash, sdt: scheduleDateTime, prd: period)
```

#### ارسال زماندار متناظر
```swift
soapClient.AddMultipleSchedule(array: [to1, to2], from: from, arrayOfMsg: [msg1, msg2], isFlash: isflash, arrayOfSt: [sche1, sche2], prd: period)
```


#### ارسال سررسید
```swift
soapClient.AddUsance(to :to, from: from, msg: text, isFlash: isflash, ss: scheduleStartDateTime, rpt: repeat, se: scheduleEndDateTime)
```

#### مشاهده وضعیت ارسال زماندار
```swift
soapClient.GetScheduleStatus(id: schId)
```

#### حذف پیامک زماندار
```swift
soapClient.RemoveSchedule(id: schId)
```

  
### وب سرویس پیامک صوتی  


#### تماس انبوه زماندار
```swift
soapClient.SendBulkSpeechText(title: title, body: bd, receivers: recs, DateToSend: dt, repeatCount: count)
```

#### تماس انبوه زماندار با انتخاب فایل
```swift
soapClient.SendBulkVoiceSMS(title: title, voiceFileId: id, receivers: recs, DateToSend: dt, repeatCount: count)
```

#### آپلود فایل صوتی
```swift
soapClient.UploadVoiceFile(title: title, base64StringFile: file)
```

####  ارسال پیامک همراه با تماس صوتی
```swift
soapClient.SendSMSWithSpeechText(body: smsBody, spch: speechBody, from: from, to: to)
```

####  ارسال پیامک همراه با تماس صوتی به صورت زمانبندی
```swift
soapClient.SendSMSWithSpeechTextBySchduleDate(body: smsBody, spch: speechBody, from: from, to: to, sche: scheduleDate)
```

####  دریافت وضعیت پیامک همراه با تماس صوتی 
```swift
soapClient.GetSendSMSWithSpeechTextStatus(id: recId)
```
  
### وب سرویس ارسال انبوه/منطقه ای

#### دریافت شناسه شاخه های بانک شماره
```swift
soapClient.GetBranchs(owner: owner)
```


#### اضافه کردن یک بانک شماره جدید
```swift
soapClient.AddBranch(name: branchName, owner: owner)
```

#### اضافه کردن شماره به بانک
```swift
soapClient.AddNumber(id: branchId, array: [num1, num2])
```

#### حذف یک بانک
```swift
soapClient.RemoveBranch(id: branchId)
```

#### ارسال انبوه از طریق بانک
```swift
soapClient.AddBulk(from: from, branch: branch, bulkType: bulkType, title: title, msg: message, rangeF: rangeFrom, rangeT: rangeTo, date: DateToSend, reqCnt: requestCount, rowFrom: rowFrom)
```

#### تعداد شماره های موجود
```swift
soapClient.GetBulkCount(branch: branch, rangeF: rangeFrom, rangeT: rangeTo)
```

#### گزارش گیری از ارسال انبوه
```swift
soapClient.GetBulkReceptions(id: bulkId, fromRows: fromRows)
```


#### تعیین وضعیت ارسال 
```swift
soapClient.GetBulkStatus(id: bulkId, sent: sent, failed: failed, status: status)
```

#### تعداد ارسال های امروز
```swift
soapClient.GetTodaySent()
```

#### تعداد ارسال های کل

```swift
soapClient.GetTotalSent()
```

#### حذف ارسال منطقه ای
```swift
soapClient.RemoveBulk(id: bulkId)
```

#### ارسال متناظر
```swift
soapClient.SendMultipleSMS(array: [to1, to2], from: from, arrayOfMsg: [msg1, msg2], isFlash: isflash, uhd: udh, arrayOfRecIds: [id1, id2], status: status)
```

#### نمایش دهنده وضعیت گزارش گیری

```swift
soapClient.UpdateBulkDelivery(id: bulkId)
```
  
### وب سرویس تیکت

#### ثبت تیکت جدید
```swift
soapClient.AddTicket(title: title, content: content, alert: aletWithSms)
```

#### جستجو و دریافت تیکت ها

```swift
soapClient.GetReceivedTickets(owner: ticketOwner, type: ticketType, keyword: keyword)
```

#### دریافت تعداد تیکت های کاربران
```swift
soapClient.GetReceivedTicketsCount(type: ticketType)
```

#### دریافت تیکت های ارسال شده
```swift
soapClient.GetSentTickets(owner: ticketOwner, type: ticketType, keyword: keyword)
```

#### دریافت تعداد تیکت های ارسال شده
```swift
soapClient.GetSentTicketsCount(type: ticketType)
```


#### پاسخگویی به تیکت
```swift
soapClient.ResponseTicket(id: ticketId, type: type, content: content, alert: alertWithSms)
```
  
### وب سرویس دفترچه تلفن


#### اضافه کردن گروه جدید
```swift
soapClient.AddGroup(name: groupName, desc: Descriptions, show: showToChilds)
```

#### اضافه کردن کاربر جدید
```swift
soapClient.AddContact(options)

```

#### بررسی موجود بودن شماره در دفترچه تلفن
```swift
soapClient.CheckMobileExistInContact(number: mobileNumber)
```

#### دریافت اطلاعات دفترچه تلفن
```swift
soapClient.GetContacts(id: groupId, keyword: keyword, cnt: count)
```
#### دریافت گروه ها
```swift
soapClient.GetGroups()
```
#### ویرایش مخاطب
```swift
soapClient.ChangeContact(options)
```

#### حذف مخاطب
```swift
soapClient.RemoveContact(number: mobilenumber)
```
#### دریافت اطلاعات مناسبت های فرد
```swift
soapClient.GetContactEvents(id: contactId)
```

### وب سرویس کاربران


#### ثبت فیش واریزی
```swift
soapClient.AddPayment(options)
```

#### اضافه کردن کاربر جدید در سامانه
```swift
soapClient.AddUser(options)

```

#### اضافه کردن کاربر جدید در سامانه(کامل)
```swift
soapClient.AddUserComplete(options)
```

#### اضافه کردن کاربر جدید در سامانه(WithLocation)
```swift
soapClient.AddUserWithLocation(options)
```
#### بدست آوردن ID کاربر
```swift
soapClient.AuthenticateUser()
```
#### تغییر اعتبار
```swift
soapClient.ChangeUserCredit(amount: amount, desc: description, user: targetUsername, gTax: GetTax)
```

#### فراموشی رمز عبور
```swift
soapClient.ForgotPassword(number: mobileNumber, email: emailAddress, user: targetUsername)
```
#### دریافت تعرفه پایه کاربر
```swift
soapClient.GetUserBasePrice(user: targetUsername)
```

#### دریافت اعتبار کاربر
```swift
soapClient.GetUserCredit(user: targetUsername)
```

#### دریافت مشخصات کاربر
```swift
soapClient.GetUserDetails(user: targetUsername)
```

#### دریافت شماره های کاربر
```swift
soapClient.GetUserNumbers()
```

#### دریافت تراکنش های کاربر
```swift
soapClient.GetUserTransactions(user: targetUsername, creditType: creditType, dateF: dateFrom, dateT: dateTo, keyword: keyword)
```

#### دریافت اطلاعات  کاربران
```swift
soapClient.GetUsers()
```


#### دریافت اطلاعات  فیلترینگ
```swift
soapClient.HasFilter(txt: text)
```


####  حذف کاربر
```swift
soapClient.RemoveUser(user: targetUsername)
```


#### مشاهده استان ها
```swift
soapClient.GetProvinces()
```

#### مشاهده کد شهرستان 
```swift
soapClient.GetCities(id: provinceId)
```


#### مشاهده تاریخ انقضای کاربر 
```swift
soapClient.GetExpireDate()
```

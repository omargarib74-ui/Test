const TEACHER_EMAIL = 'omar.garib74@gmail.com';

function doPost(e) {
  try {
    const data = JSON.parse(e.postData.contents || '{}');
    const name = data.studentName || 'غير محدد';
    const passage = data.passage || 'غير محدد';
    const score = data.score ?? '';
    const total = data.total ?? '';
    const percentage = data.percentage ?? '';

    const subject = 'نتيجة اختبار فهم المسموع - ' + name;
    const body =
      'تم إرسال نتيجة جديدة من موقع اختبار فهم المسموع.\n\n' +
      'اسم الطالب: ' + name + '\n' +
      'النص: ' + passage + '\n' +
      'الدرجة: ' + score + ' / ' + total + '\n' +
      'النسبة: ' + percentage + '%\n\n' +
      'أ/ عمر غريب';

    MailApp.sendEmail(TEACHER_EMAIL, subject, body);

    return ContentService
      .createTextOutput(JSON.stringify({ok:true}))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (err) {
    return ContentService
      .createTextOutput(JSON.stringify({ok:false, error:String(err)}))
      .setMimeType(ContentService.MimeType.JSON);
  }
}

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

exports.confirmCheckIn = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in is required.');
  const { shiftId, siteId } = request.data;
  if (!shiftId || !siteId) throw new HttpsError('invalid-argument', 'shiftId and siteId are required.');

  await db.runTransaction(async (tx) => {
    const shift = db.collection('shifts').doc(shiftId);
    tx.update(shift, { status: 'Checked In', checkedInAt: admin.firestore.FieldValue.serverTimestamp() });
    tx.set(db.collection('attendance').doc(), { shiftId, siteId, guardId: request.auth.uid, event: 'checkIn', createdAt: admin.firestore.FieldValue.serverTimestamp() });
    tx.set(db.collection('auditEvents').doc(), { actorId: request.auth.uid, action: 'Checked in', detail: siteId, type: 'attendance', createdAt: admin.firestore.FieldValue.serverTimestamp() });
  });
  return { ok: true };
});

exports.createIncidentAudit = onDocumentCreated('incidents/{incidentId}', async (event) => {
  const incident = event.data.data();
  await db.collection('auditEvents').add({ actorId: incident.reporterId || 'system', action: 'Reported incident', detail: incident.siteName || '', type: 'incidents', createdAt: admin.firestore.FieldValue.serverTimestamp() });
});

exports.detectMissedShifts = onSchedule('every 10 minutes', async () => {
  const now = admin.firestore.Timestamp.now();
  const late = await db.collection('shifts').where('status', '==', 'Pending').where('graceEndsAt', '<=', now).get();
  const batch = db.batch();
  late.docs.forEach((doc) => {
    batch.update(doc.ref, { status: 'Missed' });
    batch.set(db.collection('alerts').doc(), { type: 'Missed Shift', shiftId: doc.id, siteId: doc.data().siteId, guardId: doc.data().guardId, acknowledged: false, createdAt: admin.firestore.FieldValue.serverTimestamp() });
  });
  await batch.commit();
});

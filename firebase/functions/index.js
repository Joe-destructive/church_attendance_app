const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

/**
 * Send push notification when new Coptic year keys are generated
 */
exports.sendNewKeysNotification = functions.firestore
    .document('admin_notifications/{notificationId}')
    .onCreate(async (snap, context) => {
      const notification = snap.data();

      if (notification.type !== 'new_coptic_year_keys') {
        console.log('Not a new keys notification, skipping...');
        return null;
      }

      console.log('📱 New keys notification detected, year:', notification.year);

      try {
        const adminTokens = await getAdminDeviceTokens();

        if (adminTokens.length === 0) {
          console.log('⚠️ No admin devices found to send notification');
          return null;
        }

        console.log(`📲 Sending to ${adminTokens.length} admin devices`);

        const message = {
          notification: {
            title: 'مفاتيح جديدة 🗝️',
            body: `تم توليد مفاتيح السنة القبطية ${notification.year}`,
          },
          data: {
            type: 'new_coptic_year_keys',
            year: notification.year.toString(),
            admin_key: notification.admin_key || '',
            timestamp: notification.timestamp || '',
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
          },
          apns: {
            payload: {
              aps: {
                sound: 'default',
                badge: 1,
              },
            },
          },
          android: {
            priority: 'high',
            notification: {
              sound: 'default',
              channel_id: 'coptic_keys_channel',
            },
          },
          tokens: adminTokens,
        };

        const response = await admin.messaging().sendMulticast(message);

        console.log('✅ Notification sent successfully');
        console.log(`Success count: ${response.successCount}`);
        console.log(`Failure count: ${response.failureCount}`);

        if (response.failureCount > 0) {
          const failedTokens = [];
          response.responses.forEach((resp, idx) => {
            if (!resp.success) {
              failedTokens.push(adminTokens[idx]);
            }
          });
          console.log('Failed tokens:', failedTokens);
          await cleanupInvalidTokens(failedTokens);
        }

        return response;
      } catch (error) {
        console.error('❌ Error sending notification:', error);
        throw new functions.https.HttpsError('internal', error.message);
      }
    });

/**
 * HTTP endpoint to manually send test notification
 */
exports.sendTestNotification = functions.https.onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    res.status(403).send('Forbidden');
    return;
  }

  try {
    const adminTokens = await getAdminDeviceTokens();

    if (adminTokens.length === 0) {
      res.status(404).json({error: 'No admin devices found'});
      return;
    }

    const message = {
      notification: {
        title: 'اختبار الإشعارات 🔔',
        body: 'هذا إشعار تجريبي من تطبيق الكنيسة',
      },
      data: {
        type: 'test_notification',
        timestamp: new Date().toISOString(),
      },
      tokens: adminTokens,
    };

    const response = await admin.messaging().sendMulticast(message);

    res.json({
      success: true,
      sentTo: adminTokens.length,
      successCount: response.successCount,
      failureCount: response.failureCount,
    });
  } catch (error) {
    console.error('Test notification error:', error);
    res.status(500).json({error: error.message});
  }
});

/**
 * Get all admin device FCM tokens from Firestore
 */
async function getAdminDeviceTokens() {
  try {
    const snapshot = await admin.firestore()
        .collection('user_devices')
        .where('isAdmin', '==', true)
        .where('fcmToken', '!=', null)
        .get();

    const tokens = [];
    snapshot.forEach((doc) => {
      const data = doc.data();
      if (data.fcmToken && data.fcmToken.trim() !== '') {
        tokens.push(data.fcmToken);
      }
    });

    console.log(`Found ${tokens.length} admin device tokens`);
    return tokens;
  } catch (error) {
    console.error('Error getting admin tokens:', error);
    return [];
  }
}

/**
 * Remove invalid FCM tokens from Firestore
 */
async function cleanupInvalidTokens(invalidTokens) {
  if (invalidTokens.length === 0) return;

  try {
    const snapshot = await admin.firestore()
        .collection('user_devices')
        .where('fcmToken', 'in', invalidTokens)
        .get();

    const batch = admin.firestore().batch();
    snapshot.forEach((doc) => {
      batch.update(doc.ref, {
        fcmToken: null,
        tokenInvalid: true,
        lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    await batch.commit();
    console.log(`Cleaned up ${snapshot.size} invalid tokens`);
  } catch (error) {
    console.error('Error cleaning up tokens:', error);
  }
}
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyBKzVqZsEDNSkHALtNm_yuudNqDKQkWD54",
  authDomain: "event-checkin-app-1.firebaseapp.com",
  projectId: "event-checkin-app-1",
  storageBucket: "event-checkin-app-1.firebasestorage.app",
  messagingSenderId: "655780773167",
  appId: "1:655780773167:web:587d69c6024165cc5a35da"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const { title, body } = payload.notification ?? {};
  if (title) {
    self.registration.showNotification(title, { body: body ?? '' });
  }
});
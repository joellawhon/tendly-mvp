
importScripts('https://www.gstatic.com/firebasejs/10.11.0/firebase-app.js');
importScripts('https://www.gstatic.com/firebasejs/10.11.0/firebase-messaging.js');

firebase.initializeApp({
  apiKey: "AIzaSyC8LaaoiQS__Q_YlpJtXdlrhgJmoC9jdG0",
  authDomain: "smart-garden-coach.firebaseapp.com",
  projectId: "smart-garden-coach",
  storageBucket: "smart-garden-coach.appspot.com",
  messagingSenderId: "674543963421",
  appId: "1:674543963421:web:9fac3ec90750de2edaa5f4"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png'
  };
  self.registration.showNotification(notificationTitle, notificationOptions);
});

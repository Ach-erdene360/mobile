// Firebase Messaging Service Worker
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js');

// Firebase config
firebase.initializeApp({
  apiKey: "AIzaSyBg-BtvqT23uKOmwkFr2DOchEvf9VhF66U",
  authDomain: "lab15-a1347.firebaseapp.com",
  projectId: "lab15-a1347",
  storageBucket: "lab15-a1347.firebasestorage.app",
  messagingSenderId: "245736997786",
  appId: "1:245736997786:web:bd7303c79f7b104d203023",
  measurementId: "G-LSLPWZJJLJ"
});

const messaging = firebase.messaging();

// Background message handler
messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  
  const notificationTitle = payload.notification?.title || 'Мэдэгдэл';
  const notificationOptions = {
    body: payload.notification?.body || '',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});

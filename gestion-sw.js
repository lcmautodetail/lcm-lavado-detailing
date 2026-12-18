// Retirada de la antigua LCM Gestión: elimina sus copias locales y se desregistra.
self.addEventListener("install",event=>event.waitUntil(self.skipWaiting()));
self.addEventListener("activate",event=>event.waitUntil((async()=>{
  const keys=await caches.keys();
  await Promise.all(keys.filter(key=>key.startsWith("lcm-gestion-")).map(key=>caches.delete(key)));
  const windows=await self.clients.matchAll({type:"window",includeUncontrolled:true});
  await Promise.all(windows.map(client=>client.navigate(new URL("./gestion.html",self.location.href).href).catch(()=>null)));
  await self.registration.unregister();
})()));

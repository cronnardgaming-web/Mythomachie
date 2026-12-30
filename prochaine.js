/* Mythomachie : prochaine version (1.1).
   Fichier vide pour l’instant : la 1.0 est maintenant dans index.html.
   Se pose à côté de index.html. Les joueurs ne voient son contenu qu’à la date choisie dans l’admin. */
(() => {
  // Joueur dont le navigateur garde encore l’ancien index.html : on recharge la page une fois pour lui donner le nouveau.
  if(typeof SOCLE==="undefined"){ try { if(!sessionStorage.getItem("mytho-maj-1.0")){ sessionStorage.setItem("mytho-maj-1.0", "1"); location.reload(); } } catch(e) {} }
  window.MYTHO_PROCHAINE = {numero:"1.1", nom:"Prochaine version", vide:true, brouillon:true, resume:[], remplace:{}};
})();

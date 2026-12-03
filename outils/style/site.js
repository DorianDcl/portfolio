// Petites améliorations. Le site reste entièrement lisible sans JavaScript.
(function () {
  "use strict";

  // 1. Adresse de courriel reconstituée (limite la collecte par les robots).
  document.querySelectorAll("a.courriel").forEach(function (lien) {
    var adresse = lien.dataset.u + "@" + lien.dataset.d;
    lien.href = "mailto:" + adresse;
    lien.textContent = adresse;
  });

  // 2. Filtres de la liste des réalisations.
  var formulaire = document.getElementById("filtres");
  var liste = document.getElementById("liste-rea");
  if (formulaire && liste) {
    var lignes = Array.prototype.slice.call(liste.querySelectorAll("li.rea"));
    var sections = Array.prototype.slice.call(liste.querySelectorAll("section.domaine"));
    var compteur = document.getElementById("compteur");
    var aucune = document.getElementById("aucune");
    var filtrer = function () {
      var c = formulaire.competence.value;
      var p = formulaire.periode.value;
      var t = formulaire.technologie.value;
      var visibles = 0;
      lignes.forEach(function (ligne) {
        var ok = (!c || ligne.dataset.competences.split(" ").indexOf(c) !== -1) &&
                 (!p || ligne.dataset.periode === p) &&
                 (!t || ligne.dataset.technologies.split(" ").indexOf(t) !== -1);
        ligne.hidden = !ok;
        if (ok) { visibles += 1; }
      });
      compteur.textContent = visibles + " réalisation" + (visibles > 1 ? "s" : "") +
        (visibles < lignes.length ? " sur " + lignes.length : "");
      aucune.hidden = visibles !== 0;
      // Masque les domaines dont aucun projet ne correspond aux filtres
      sections.forEach(function (section) {
        section.hidden = !section.querySelector("li.rea:not([hidden])");
      });
    };
    formulaire.hidden = false;
    formulaire.addEventListener("change", filtrer);
    formulaire.addEventListener("reset", function () { setTimeout(filtrer, 0); });
    // Filtre transmis par l'adresse, par exemple ?competence=mode-projet
    var parametres = new URLSearchParams(location.search);
    ["competence", "periode", "technologie"].forEach(function (nom) {
      if (parametres.get(nom)) { formulaire[nom].value = parametres.get(nom); }
    });
    filtrer();
  }

  // 3. Formulaire de contact : envoi sans quitter la page (sinon, envoi classique).
  var contact = document.getElementById("formulaire-contact");
  if (contact && window.fetch) {
    var etat = document.getElementById("formulaire-etat");
    var bouton = contact.querySelector("button[type=submit]");
    contact.addEventListener("submit", function (evenement) {
      evenement.preventDefault();
      bouton.disabled = true;
      etat.className = "formulaire-etat";
      etat.textContent = "Envoi en cours…";
      fetch(contact.action, { method: "POST", body: new FormData(contact), headers: { Accept: "application/json" } })
        .then(function (reponse) {
          if (!reponse.ok) { throw new Error(); }
          contact.reset();
          etat.className = "formulaire-etat ok";
          etat.textContent = "Merci, votre message a bien été envoyé. Je vous répondrai rapidement.";
        })
        .catch(function () {
          etat.className = "formulaire-etat erreur";
          etat.textContent = "Le message n'a pas pu être envoyé. Réessayez, ou écrivez-moi directement à l'adresse ci-dessous.";
        })
        .then(function () { bouton.disabled = false; });
    });
  }

  // 4. Agrandissement des captures d'écran.
  var visionneuse = document.getElementById("visionneuse");
  if (visionneuse && typeof visionneuse.showModal === "function") {
    var image = visionneuse.querySelector("img");
    var legende = visionneuse.querySelector("p");
    document.querySelectorAll(".galerie a[data-grand]").forEach(function (lien) {
      lien.addEventListener("click", function (evenement) {
        evenement.preventDefault();
        image.src = lien.dataset.grand;
        image.alt = lien.dataset.legende;
        legende.textContent = lien.dataset.legende;
        visionneuse.showModal();
      });
    });
    visionneuse.addEventListener("click", function (evenement) {
      if (evenement.target === visionneuse) { visionneuse.close(); }
    });
  }
})();

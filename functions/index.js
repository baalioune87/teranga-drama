/**
 * Teranga Drama — Cloud Functions de confirmation de paiement.
 *
 * Flux : l'utilisateur paie via Wave / Orange Money / Free Money.
 * Le fournisseur appelle notre webhook -> on vérifie la signature,
 * on crédite l'abonnement dans Firestore (users/{uid}.plan / planExpiresAt).
 *
 * Déploiement : firebase deploy --only functions
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const crypto = require("crypto");

admin.initializeApp();
const db = admin.firestore();

/** Durées d'abonnement par forfait (jours). */
const PLAN_DURATIONS = {
  "Découverte": 7, // hebdomadaire
  "Populaire": 30, // mensuel
  "Famille": 30,
};

/** Prix valides en FCFA — on refuse tout montant falsifié. */
const PLAN_PRICES = {
  "Découverte": 500,
  "Populaire": 1000,
  "Famille": 2500,
};

/**
 * Active (ou prolonge) l'abonnement d'un utilisateur.
 * @param {string} uid  ID Firebase Auth de l'utilisateur.
 * @param {string} plan Nom du forfait (Découverte | Populaire | Famille).
 * @param {string} provider wave | orange_money | free_money
 * @param {string} transactionId Identifiant unique de la transaction.
 */
async function activateSubscription(uid, plan, provider, transactionId) {
  const txRef = db.collection("payments").doc(transactionId);
  const durationDays = PLAN_DURATIONS[plan];
  if (!durationDays) throw new Error(`Forfait inconnu : ${plan}`);

  // Idempotence : ne jamais activer deux fois la même transaction.
  const result = await db.runTransaction(async (tx) => {
    const txDoc = await tx.get(txRef);
    if (txDoc.exists) return { alreadyProcessed: true };

    const userRef = db.collection("users").doc(uid);
    const userDoc = await tx.get(userRef);
    if (!userDoc.exists) throw new Error(`Utilisateur inconnu : ${uid}`);

    // Prolonger à partir de la date d'expiration actuelle si encore actif.
    const currentExpiry = userDoc.data().planExpiresAt
      ? userDoc.data().planExpiresAt.toDate()
      : new Date(0);
    const base = currentExpiry > new Date() ? currentExpiry : new Date();
    const newExpiry = new Date(base.getTime() + durationDays * 86400000);

    tx.set(txRef, {
      uid, plan, provider, amountFcfa: PLAN_PRICES[plan],
      status: "confirmed", createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    tx.update(userRef, {
      plan,
      planExpiresAt: admin.firestore.Timestamp.fromDate(newExpiry),
    });
    return { alreadyProcessed: false, newExpiry };
  });

  if (!result.alreadyProcessed) {
    // Notification push « Votre abonnement est actif » (optionnel).
    // await admin.messaging().send({...});
    functions.logger.info(`Abonnement activé : ${uid} -> ${plan}`);
  }
  return result;
}

/* ------------------------------------------------------------------ */
/* WAVE — Webhook officiel : https://docs.wave.com                     */
/* Signature : en-tête "Wave-Signature" (HMAC-SHA256 du corps brut).   */
/* ------------------------------------------------------------------ */
exports.waveWebhook = functions
  .runWith({ secrets: ["WAVE_WEBHOOK_SECRET"] })
  .https.onRequest(async (req, res) => {
    try {
      const raw = req.rawBody.toString("utf8");
      const signature = req.get("Wave-Signature") || "";
      const expected = "t=" + Math.floor(Date.now() / 1000) + ",";
      // Wave signe : "t=<timestamp>,v1=<hmac>". Vérifier la fenêtre 5 min.
      const parts = Object.fromEntries(
        signature.split(",").map((kv) => kv.split("="))
      );
      const age = Math.floor(Date.now() / 1000) - Number(parts.t || 0);
      const hmac = crypto
        .createHmac("sha256", process.env.WAVE_WEBHOOK_SECRET)
        .update(expected + raw)
        .digest("hex");
      if (age > 300 || hmac !== parts.v1) {
        return res.status(401).send("Signature invalide");
      }

      const event = JSON.parse(raw);
      // checkout.session.completed -> paiement réussi
      if (event.type === "checkout.session.completed") {
        const data = event.data;
        const uid = data.client_reference; // on passe l'uid à la création du checkout
        const plan = data.metadata && data.metadata.plan;
        const amount = Number(data.amount || data.checkout?.amount || 0);
        if (amount < PLAN_PRICES[plan]) {
          return res.status(400).send("Montant insuffisant");
        }
        await activateSubscription(uid, plan, "wave", event.id);
      }
      res.status(200).send("ok");
    } catch (e) {
      functions.logger.error("waveWebhook", e);
      res.status(500).send("erreur");
    }
  });

/* ------------------------------------------------------------------ */
/* ORANGE MONEY Sénégal — API Web Payment.                             */
/* Le statut final est récupéré via le callback du marchand, signé par  */
/* le jeton OAuth de l'API Orange (vérification serveur à serveur).     */
/* ------------------------------------------------------------------ */
exports.orangeMoneyCallback = functions
  .runWith({ secrets: ["OM_MERCHANT_KEY"] })
  .https.onRequest(async (req, res) => {
    try {
      const { txnid, payToken, uid, plan, amount, status } = req.body;
      const sig = crypto
        .createHmac("sha256", process.env.OM_MERCHANT_KEY)
        .update(`${txnid}${payToken}${amount}`)
        .digest("hex");
      if (req.get("X-Signature") !== sig) {
        return res.status(401).send("Signature invalide");
      }
      if (status === "SUCCESS" && amount >= PLAN_PRICES[plan]) {
        await activateSubscription(uid, plan, "orange_money", txnid);
      }
      res.status(200).send("ok");
    } catch (e) {
      functions.logger.error("orangeMoneyCallback", e);
      res.status(500).send("erreur");
    }
  });

/* ------------------------------------------------------------------ */
/* FREE MONEY (Expresso Sénégal) — webhook marchand à convenir avec    */
/* l'opérateur ; même logique : signature HMAC + vérification montant. */
/* ------------------------------------------------------------------ */
exports.freeMoneyWebhook = functions
  .runWith({ secrets: ["FM_WEBHOOK_SECRET"] })
  .https.onRequest(async (req, res) => {
    try {
      const raw = req.rawBody.toString("utf8");
      const hmac = crypto
        .createHmac("sha256", process.env.FM_WEBHOOK_SECRET)
        .update(raw)
        .digest("hex");
      if (req.get("X-FM-Signature") !== hmac) {
        return res.status(401).send("Signature invalide");
      }
      const { transactionId, uid, plan, amount, status } = JSON.parse(raw);
      if (status === "SUCCESS" && amount >= PLAN_PRICES[plan]) {
        await activateSubscription(uid, plan, "free_money", transactionId);
      }
      res.status(200).send("ok");
    } catch (e) {
      functions.logger.error("freeMoneyWebhook", e);
      res.status(500).send("erreur");
    }
  });

/**
 * Tâche planifiée : rétrograde les abonnements expirés (plan -> free),
 * exécutée chaque heure. Les règles Firestore interdisant au client de
 * modifier plan/planExpiresAt, c'est la seule voie de changement.
 */
exports.expireSubscriptions = functions.pubsub
  .schedule("every 60 minutes")
  .timeZone("Africa/Dakar")
  .onRun(async () => {
    const now = admin.firestore.Timestamp.now();
    const expired = await db
      .collection("users")
      .where("plan", "!=", "free")
      .where("planExpiresAt", "<", now)
      .get();
    const batch = db.batch();
    expired.forEach((doc) =>
      batch.update(doc.ref, { plan: "free", planExpiresAt: null })
    );
    await batch.commit();
    functions.logger.info(`Abonnements expirés : ${expired.size}`);
    return null;
  });

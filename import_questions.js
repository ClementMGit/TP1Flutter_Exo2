const admin = require("firebase-admin");
const fs = require("fs");

const serviceAccount = require("./serviceAccountKey.json"); // télécharge depuis Firebase Console

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const data = JSON.parse(fs.readFileSync("questions.json", "utf8"));

async function main() {
  for (const q of data.questions) {
    await db.collection("questions").doc(`${q.id}`).set({
      category: q.category,
      text: q.question,
      options: q.answers,
      answerIndex: q.correctIndex
    });
    console.log(`Imported question ${q.id}`);
  }
  console.log("Import terminé !");
}

main().catch(console.error);

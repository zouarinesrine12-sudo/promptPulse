
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

const fs = require("fs");
const path = require("path");

// ======================================
// 1. CONNEXION FIREBASE
// ======================================

const serviceAccount = require("./serviceAccountKey.json");

initializeApp({
  credential: cert(serviceAccount),
});

const db = getFirestore();

// ======================================
// 2. GOUVERNORATS AUTORISÉS
// ======================================

const governorates = [
  "Tunis",
  "Ariana",
  "Ben Arous",
  "Manouba",
  "Nabeul",
  "Zaghouan",
  "Bizerte",
  "Béja",
  "Jendouba",
  "Le Kef",
  "Siliana",
  "Sousse",
  "Monastir",
  "Mahdia",
  "Sfax",
  "Kairouan",
  "Kasserine",
  "Sidi Bouzid",
  "Gabès",
  "Médenine",
  "Tataouine",
  "Gafsa",
  "Tozeur",
  "Kébili",
];

// ======================================
// 3. RÉCUPÉRER LE GOUVERNORAT
// ======================================

const governorate = process.argv[2];

if (!governorates.includes(governorate)) {
  console.error("Gouvernorat invalide ou manquant.");
  console.log("Gouvernorats disponibles :");
  console.log(governorates.join(", "));
  process.exit(1);
}

// ======================================
// 4. CONSTRUIRE LE NOM DU FICHIER JSON
// ======================================

function normalizeName(name) {
  return name
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/\s+/g, "_");
}

const fileName = normalizeName(governorate) + ".json";

const filePath = path.join(
  __dirname,
  "..",
  "data",
  "places",
  fileName
);

if (!fs.existsSync(filePath)) {
  console.error("Fichier JSON introuvable :", filePath);
  process.exit(1);
}

// ======================================
// 5. LIRE LE JSON
// ======================================

let osmData;

try {
  osmData = JSON.parse(fs.readFileSync(filePath, "utf8"));
} catch (error) {
  console.error("Erreur de lecture du JSON :", error.message);
  process.exit(1);
}

if (!Array.isArray(osmData.elements)) {
  console.error("Format JSON invalide : tableau elements manquant.");
  process.exit(1);
}

// ======================================
// 6. IDENTIFIER LA CATÉGORIE
// ======================================

function getCategory(tags) {
  if (tags.amenity === "pharmacy") {
    return "Pharmacie";
  }

  if (
    tags.amenity === "doctors" ||
    tags.healthcare === "doctor"
  ) {
    return "Médecin";
  }

  if (
    tags.amenity === "clinic" ||
    tags.amenity === "hospital"
  ) {
    return "Clinique";
  }

  if (tags.healthcare === "laboratory") {
    return "Laboratoire";
  }

  return null;
}

// ======================================
// 7. CONVERTIR UN ÉTABLISSEMENT
// ======================================

function convertPlace(element) {
  const tags = element.tags || {};

  const latitude = element.lat ?? element.center?.lat;
  const longitude = element.lon ?? element.center?.lon;

  const category = getCategory(tags);

  if (
    !category ||
    !tags.name ||
    latitude == null ||
    longitude == null
  ) {
    return null;
  }

  const addressParts = [
    tags["addr:housenumber"],
    tags["addr:street"],
    tags["addr:suburb"],
    tags["addr:city"],
  ].filter(Boolean);

  return {
    id: `osm_${element.type}_${element.id}`,
    name: tags.name,
    category: category,
    governorate: governorate,

    address: addressParts.length > 0
      ? addressParts.join(", ")
      : "Adresse non renseignée",

    latitude: Number(latitude),
    longitude: Number(longitude),

    phone: tags.phone || tags["contact:phone"] || "",

    // Valeur provisoire, pas une vérification réelle des horaires
    isOpen: true,

    openingHours: tags.opening_hours || "",
    source: "OpenStreetMap",
    osmId: String(element.id),
  };
}

// ======================================
// 8. IMPORTER DANS FIRESTORE
// ======================================

async function importPlaces() {
  const places = osmData.elements
    .map(convertPlace)
    .filter(Boolean);

  console.log("--------------------------------");
  console.log("Gouvernorat :", governorate);
  console.log("Fichier :", fileName);
  console.log("Éléments Overpass :", osmData.elements.length);
  console.log("Établissements valides :", places.length);
  console.log("--------------------------------");

  if (places.length === 0) {
    console.log("Aucun établissement valide. Import annulé.");
    return;
  }

  // Lots de 400 documents
  for (let i = 0; i < places.length; i += 400) {
    const batch = db.batch();

    const group = places.slice(i, i + 400);

    for (const place of group) {
      const { id, ...data } = place;

      const documentRef = db
        .collection("places")
        .doc(id);

      // Mise à jour ou création, sans supprimer les autres documents
      batch.set(documentRef, data, { merge: true });
    }

    await batch.commit();

    console.log(
      `${Math.min(i + 400, places.length)} / ${places.length} importés`
    );
  }

  console.log("--------------------------------");
  console.log("Importation terminée :", governorate);
  console.log("--------------------------------");
}

// ======================================
// 9. EXÉCUTER
// ======================================

importPlaces()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("Erreur pendant l'importation :", error);
    process.exit(1);
  });

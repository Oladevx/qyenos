/**
 * QYENOS — Seed Eval Cases Script (Loop 170)
 * Seeds synthetic test scenarios into evalDatasets/cropRecommendation/cases
 * for automated nightly regression evaluation.
 */

const admin = require('firebase-admin');

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

const EVAL_CASES = [
  {
    caseId: 'case_001_guinea_savanna_rice',
    scenario: {
      soilProfile: { ph: 6.2, soilType: 'Loamy', nitrogenPpm: 55 },
      weatherSnapshot: { condition: 'Rainy', humidityPercent: 80, windKph: 10 },
      zoneCode: 'guinea_savanna',
      farmSizeHectares: 2.0,
    },
    acceptableTopCrops: ['rice', 'maize'],
    curatedBy: 'Qyenos Agronomy Team',
    curatedAt: new Date().toISOString(),
  },
  {
    caseId: 'case_002_sudan_savanna_drought',
    scenario: {
      soilProfile: { ph: 6.8, soilType: 'Sandy', nitrogenPpm: 30 },
      weatherSnapshot: { condition: 'Sunny', humidityPercent: 40, windKph: 15 },
      zoneCode: 'sudan_savanna',
      farmSizeHectares: 1.5,
    },
    acceptableTopCrops: ['groundnut', 'sorghum', 'cowpea'],
    curatedBy: 'Qyenos Agronomy Team',
    curatedAt: new Date().toISOString(),
  },
  {
    caseId: 'case_003_humid_forest_tuber',
    scenario: {
      soilProfile: { ph: 5.8, soilType: 'Clay', nitrogenPpm: 45 },
      weatherSnapshot: { condition: 'Humid', humidityPercent: 85, windKph: 8 },
      zoneCode: 'humid_forest',
      farmSizeHectares: 3.0,
    },
    acceptableTopCrops: ['cassava', 'yam'],
    curatedBy: 'Qyenos Agronomy Team',
    curatedAt: new Date().toISOString(),
  },
  {
    caseId: 'case_004_mixed_optimal',
    scenario: {
      soilProfile: { ph: 6.5, soilType: 'Loamy', nitrogenPpm: 60 },
      weatherSnapshot: { condition: 'Partly Cloudy', humidityPercent: 65, windKph: 12 },
      zoneCode: 'derived_savanna',
      farmSizeHectares: 1.0,
    },
    acceptableTopCrops: ['maize', 'cassava', 'tomato', 'cowpea'],
    curatedBy: 'Qyenos Agronomy Team',
    curatedAt: new Date().toISOString(),
  },
  {
    caseId: 'case_005_acidic_soil_resilience',
    scenario: {
      soilProfile: { ph: 5.0, soilType: 'Sandy', nitrogenPpm: 25 },
      weatherSnapshot: { condition: 'Sunny', humidityPercent: 50, windKph: 14 },
      zoneCode: 'sudan_savanna',
      farmSizeHectares: 2.5,
    },
    acceptableTopCrops: ['cassava', 'cowpea'],
    curatedBy: 'Qyenos Agronomy Team',
    curatedAt: new Date().toISOString(),
  },
];

async function seedEvalCases() {
  console.log('🧪 Seeding Crop Recommendation Eval Cases (Loop 170)...');
  const collectionRef = db.collection('evalDatasets').doc('cropRecommendation').collection('cases');

  for (const c of EVAL_CASES) {
    await collectionRef.doc(c.caseId).set(c, { merge: true });
  }

  console.log(`✅ Seeded ${EVAL_CASES.length} eval cases successfully!`);
}

if (require.main === module) {
  seedEvalCases().catch(console.error);
}

module.exports = { EVAL_CASES, seedEvalCases };

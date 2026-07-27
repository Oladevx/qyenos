/**
 * QYENOS — Crop Database Seeding Script (Loop 147)
 * Populates expanded crops/{cropId} schema for 8 Nigerian staple crops.
 * Sourced from IITA, FAO STAT, and Nigerian Ministry of Agriculture publications.
 * Uses merge: true for additive seeding preserving foreign key relationships.
 */

const admin = require('firebase-admin');

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

const CROPS_DATA = [
  {
    id: 'maize',
    name: 'Maize',
    category: 'Cereal',
    imageUrl: 'https://images.unsplash.com/photo-1551754655-cd27e38d2076',
    description: 'Major staple cereal crop widely cultivated across Nigerian agro-ecological zones.',
    commonNames: { yoruba: 'Agbado', hausa: 'Masara', igbo: 'Ọka' },
    typicalYieldPerHectare: 2500, // kg/ha (IITA / NBS 2023)
    typicalInputCostPerHectare: 85000, // NGN/ha
    waterRequirement: 'medium',
    soilPhMin: 5.5,
    soilPhMax: 7.5,
    source: 'IITA Bulletin 2023 & Nigerian ADP Sourcing Guidelines',
  },
  {
    id: 'rice',
    name: 'Rice',
    category: 'Cereal',
    imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c',
    description: 'High-demand staple cereal grown in lowland paddies and upland ecosystems.',
    commonNames: { yoruba: 'Ìrèsì', hausa: 'Shinkafa', igbo: 'Ọsịkapa' },
    typicalYieldPerHectare: 2800, // kg/ha (FAOSTAT / RIFAN)
    typicalInputCostPerHectare: 120000, // NGN/ha
    waterRequirement: 'high',
    soilPhMin: 5.5,
    soilPhMax: 7.0,
    source: 'FAOSTAT Nigeria & Rice Farmers Association (RIFAN)',
  },
  {
    id: 'cassava',
    name: 'Cassava',
    category: 'Tuber',
    imageUrl: 'https://images.unsplash.com/photo-1592394533824-9440e5d68530',
    description: 'Drought-tolerant root tuber essential for garri, fufu, and industrial starch.',
    commonNames: { yoruba: 'Ẹ̀gẹ̀dẹ̀', hausa: 'Rogo', igbo: 'Ji akpu' },
    typicalYieldPerHectare: 15000, // kg/ha (IITA High-Yield Cultivars)
    typicalInputCostPerHectare: 60000, // NGN/ha
    waterRequirement: 'low',
    soilPhMin: 5.5,
    soilPhMax: 7.0,
    source: 'IITA Cassava Breeding Program 2023',
  },
  {
    id: 'yam',
    name: 'Yam',
    category: 'Tuber',
    imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d',
    description: 'Premium food tuber with high commercial and cultural value in West Africa.',
    commonNames: { yoruba: 'Isu', hausa: 'Doya', igbo: 'Ji' },
    typicalYieldPerHectare: 8000, // kg/ha (NBS / Federal Ministry of Agriculture)
    typicalInputCostPerHectare: 95000, // NGN/ha
    waterRequirement: 'medium',
    soilPhMin: 5.5,
    soilPhMax: 7.0,
    source: 'Federal Ministry of Agriculture & Rural Development',
  },
  {
    id: 'sorghum',
    name: 'Sorghum',
    category: 'Cereal',
    imageUrl: 'https://images.unsplash.com/photo-1622383563227-04401ab4e5ea',
    description: 'Resilient dryland cereal vital for food security in Savanna zones.',
    commonNames: { yoruba: 'Ọkà bàbá', hausa: 'Dawa', igbo: 'Ọka oji' },
    typicalYieldPerHectare: 1800, // kg/ha (ICRISAT / IAR Samaru)
    typicalInputCostPerHectare: 55000, // NGN/ha
    waterRequirement: 'low',
    soilPhMin: 5.5,
    soilPhMax: 7.5,
    source: 'Institute for Agricultural Research (IAR) Samaru',
  },
  {
    id: 'groundnut',
    name: 'Groundnut',
    category: 'Legume',
    imageUrl: 'https://images.unsplash.com/photo-1567892999338-969192887a96',
    description: 'Nitrogen-fixing legume producing edible oilseeds and protein-rich haulms.',
    commonNames: { yoruba: 'Ẹ̀pa', hausa: 'Gyada', igbo: 'Ahụ ọhụọ' },
    typicalYieldPerHectare: 1200, // kg/ha (IAR / ICRISAT)
    typicalInputCostPerHectare: 45000, // NGN/ha
    waterRequirement: 'low',
    soilPhMin: 5.5,
    soilPhMax: 7.0,
    source: 'ICRISAT Groundnut Program West Africa',
  },
  {
    id: 'cowpea',
    name: 'Cowpea',
    category: 'Legume',
    imageUrl: 'https://images.unsplash.com/photo-1551462147-37885acc36f1',
    description: 'Short-duration legume key to food security and soil nitrogen enhancement.',
    commonNames: { yoruba: 'Ẹ̀wà', hausa: 'Wake', igbo: 'Akịdị' },
    typicalYieldPerHectare: 900, // kg/ha (IITA Cowpea Improvement)
    typicalInputCostPerHectare: 35000, // NGN/ha
    waterRequirement: 'low',
    soilPhMin: 6.0,
    soilPhMax: 7.5,
    source: 'IITA Grain Legume Research Report',
  },
  {
    id: 'tomato',
    name: 'Tomato',
    category: 'Horticulture',
    imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea',
    description: 'High-value vegetable crop widely grown under irrigation and rainfed systems.',
    commonNames: { yoruba: 'Tọmátì', hausa: 'Tumatir', igbo: 'Tomato' },
    typicalYieldPerHectare: 20000, // kg/ha (NIHORT)
    typicalInputCostPerHectare: 150000, // NGN/ha
    waterRequirement: 'high',
    soilPhMin: 5.5,
    soilPhMax: 7.5,
    source: 'National Horticultural Research Institute (NIHORT)',
  },
];

async function seedCrops() {
  console.log('🌱 Seeding expanded Crop Database (Loop 147)...');
  const batch = db.batch();

  for (const crop of CROPS_DATA) {
    const docRef = db.collection('crops').doc(crop.id);
    batch.set(docRef, crop, { merge: true });
  }

  await batch.commit();
  console.log(`✅ Successfully seeded ${CROPS_DATA.length} crops!`);
}

if (require.main === module) {
  seedCrops().catch(console.error);
}

module.exports = { CROPS_DATA, seedCrops };

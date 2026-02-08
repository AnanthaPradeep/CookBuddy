require("dotenv").config();
const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

const langs = ["en", "ta", "ml", "hi"];

async function createDish({
  region,
  country,
  cuisine,
  difficulty,
  cookTime,
  isPopular,
  isVeg,
  name,
  summary,
  ingredients,
  steps,
  tips,
  images,
  videoUrl,
}) {
  const created = await prisma.dish.create({
    data: {
      region: { connect: { name: region } },
      country: { connect: { name: country } },
      cuisine: { connect: { name: cuisine } },
      difficulty,
      cookTime,
      isPopular,
      isVeg,
      translations: {
        create: langs.map((lang) => ({
          lang,
          name: name[lang],
          summary: summary?.[lang] || null,
        })),
      },
      ingredients: {
        create: ingredients.map((ingredient, index) => ({
          order: index + 1,
          translations: {
            create: langs.map((lang) => ({
              lang,
              text: ingredient[lang],
            })),
          },
        })),
      },
      steps: {
        create: steps.map((step, index) => ({
          order: index + 1,
          translations: {
            create: langs.map((lang) => ({
              lang,
              text: step[lang],
            })),
          },
        })),
      },
      tips: {
        create: tips.map((tip, index) => ({
          order: index + 1,
          translations: {
            create: langs.map((lang) => ({
              lang,
              text: tip[lang],
            })),
          },
        })),
      },
      media: {
        create: [
          ...images.map((url, index) => ({
            type: "IMAGE",
            url,
            order: index + 1,
          })),
          ...(videoUrl ? [{ type: "VIDEO", url: videoUrl, order: 1 }] : []),
        ],
      },
    },
  });

  return created;
}

async function main() {
  await prisma.media.deleteMany();
  await prisma.tipTranslation.deleteMany();
  await prisma.tip.deleteMany();
  await prisma.stepTranslation.deleteMany();
  await prisma.step.deleteMany();
  await prisma.dishIngredientTranslation.deleteMany();
  await prisma.dishIngredient.deleteMany();
  await prisma.dishTranslation.deleteMany();
  await prisma.dish.deleteMany();
  await prisma.cuisine.deleteMany();
  await prisma.country.deleteMany();
  await prisma.region.deleteMany();

  const regionSouthAsia = await prisma.region.create({ data: { name: "South Asia" } });
  const regionEastAsia = await prisma.region.create({ data: { name: "East Asia" } });
  const regionEurope = await prisma.region.create({ data: { name: "Europe" } });
  const regionAmericas = await prisma.region.create({ data: { name: "Americas" } });
  const regionMiddleEast = await prisma.region.create({ data: { name: "Middle East" } });
  const regionAfrica = await prisma.region.create({ data: { name: "Africa" } });

  const countryIndia = await prisma.country.create({
    data: { name: "India", regionId: regionSouthAsia.id },
  });
  const countryJapan = await prisma.country.create({
    data: { name: "Japan", regionId: regionEastAsia.id },
  });
  const countryItaly = await prisma.country.create({
    data: { name: "Italy", regionId: regionEurope.id },
  });
  const countryMexico = await prisma.country.create({
    data: { name: "Mexico", regionId: regionAmericas.id },
  });
  const countryLebanon = await prisma.country.create({
    data: { name: "Lebanon", regionId: regionMiddleEast.id },
  });
  const countryNigeria = await prisma.country.create({
    data: { name: "Nigeria", regionId: regionAfrica.id },
  });

  const cuisineHyderabadi = await prisma.cuisine.create({
    data: { name: "Hyderabadi", countryId: countryIndia.id },
  });
  const cuisineKansai = await prisma.cuisine.create({
    data: { name: "Kansai", countryId: countryJapan.id },
  });
  const cuisineNaples = await prisma.cuisine.create({
    data: { name: "Neapolitan", countryId: countryItaly.id },
  });
  const cuisineYucatan = await prisma.cuisine.create({
    data: { name: "Yucatán", countryId: countryMexico.id },
  });
  const cuisineLevant = await prisma.cuisine.create({
    data: { name: "Levantine", countryId: countryLebanon.id },
  });
  const cuisineLagos = await prisma.cuisine.create({
    data: { name: "Lagos", countryId: countryNigeria.id },
  });

  await createDish({
    region: regionSouthAsia.name,
    country: countryIndia.name,
    cuisine: cuisineHyderabadi.name,
    difficulty: "Medium",
    cookTime: 45,
    isPopular: true,
    isVeg: false,
    name: {
      en: "Chicken Biryani",
      ta: "சிக்கன் பிரியாணி",
      ml: "ചിക്കൻ ബിരിയാണി",
      hi: "चिकन बिरयानी",
    },
    summary: {
      en: "Aromatic basmati rice layered with spiced chicken.",
      ta: "மசாலா சிக்கனுடன் அடுக்கப்பட்ட மணமிக்க பாஸ்மதி அரிசி.",
      ml: "മസാല ചേർന്ന ചിക്കൻ സഹിതം പാകം ചെയ്ത ബാസ്മതി അരി.",
      hi: "मसालेदार चिकन के साथ खुशबूदार बासमती चावल की परतें।",
    },
    ingredients: [
      { en: "Basmati rice", ta: "பாஸ்மதி அரிசி", ml: "ബാസ്മതി അരി", hi: "बासमती चावल" },
      { en: "Chicken", ta: "சிக்கன்", ml: "ചിക്കൻ", hi: "चिकन" },
      { en: "Garam masala", ta: "கரம் மசாலா", ml: "ഗരം മസാല", hi: "गरम मसाला" },
    ],
    steps: [
      {
        en: "Wash rice and soak for 30 minutes.",
        ta: "அரிசியை கழுவி 30 நிமிடம் ஊறவைக்கவும்.",
        ml: "അരി കഴുകി 30 മിനിറ്റ് നനയ്‌ക്കുക.",
        hi: "चावल धोकर 30 मिनट भिगो दें।",
      },
      {
        en: "Cook chicken with spices until tender.",
        ta: "சிக்கனை மசாலாவுடன் நன்றாக வெந்துவர வரை சமைக்கவும்.",
        ml: "മസാലയോടെ ചിക്കൻ മൃദുവാകുന്നതുവരെ വേവിക്കുക.",
        hi: "चिकन को मसालों के साथ नरम होने तक पकाएं।",
      },
    ],
    tips: [
      {
        en: "Rest the biryani for 10 minutes before serving.",
        ta: "சர்வ் செய்வதற்கு முன் 10 நிமிடம் ஓய்வெடுக்க விடவும்.",
        ml: "സർവ് ചെയ്യുന്നതിന് മുമ്പ് 10 മിനിറ്റ് വിശ്രമിപ്പിക്കുക.",
        hi: "परोसने से पहले 10 मिनट के लिए ढककर रखें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1604908176997-125f25cc6f3d",
    ],
    videoUrl: "https://sample-videos.com/video321/mp4/720/big_buck_bunny_720p_1mb.mp4",
  });

  await createDish({
    region: regionEastAsia.name,
    country: countryJapan.name,
    cuisine: cuisineKansai.name,
    difficulty: "Easy",
    cookTime: 20,
    isPopular: false,
    isVeg: true,
    name: {
      en: "Vegetable Udon",
      ta: "காய்கறி உடோன்",
      ml: "വെജിറ്റബിൾ ഉഡോൺ",
      hi: "सब्ज़ी उडोन",
    },
    summary: {
      en: "Thick noodles simmered in a light broth with vegetables.",
      ta: "காய்கறிகளுடன் हल्का சாறு உடனே thick noodles.",
      ml: "കായ്കറികളോടെ ലഘുവായ ബ്രോത്തിലേക്ക് കട്ടിയുള്ള നൂഡിൽസ്.",
      hi: "हल्के शोरबे में सब्ज़ियों के साथ मोटे नूडल्स।",
    },
    ingredients: [
      { en: "Udon noodles", ta: "உடோன் நூடுல்ஸ்", ml: "ഉഡോൺ നൂഡിൽസ്", hi: "उडोन नूडल्स" },
      { en: "Mushrooms", ta: "காளான்", ml: "കൂൺ", hi: "मशरूम" },
      { en: "Soy sauce", ta: "சோயா சாஸ்", ml: "സോയ സോസ്", hi: "सोया सॉस" },
    ],
    steps: [
      {
        en: "Boil noodles until tender.",
        ta: "நூடுல்ஸை மென்மையாக வேகவைக்கவும்.",
        ml: "നൂഡിൽസ് മൃദുവാകുന്നതുവരെ വേവിക്കുക.",
        hi: "नूडल्स को नरम होने तक उबालें।",
      },
      {
        en: "Simmer vegetables in broth and add noodles.",
        ta: "காய்கறிகளைச் சாற்றில் கொதிக்க வைத்து நூடுல்ஸை சேர்க்கவும்.",
        ml: "ബ്രോത്തിലേക്ക് കായ്കറികൾ വേവിച്ച് നൂഡിൽസ് ചേർക്കുക.",
        hi: "शोरबे में सब्ज़ियां पकाकर नूडल्स मिलाएं।",
      },
    ],
    tips: [
      {
        en: "Add chili oil for extra heat.",
        ta: "மேலும் காரத்திற்காக மிளகாய் எண்ணெயை சேர்க்கவும்.",
        ml: "കൂടുതൽ ചൂടിന് ചില്ലി ഓയിൽ ചേർക്കുക.",
        hi: "अधिक तीखापन के लिए चिली ऑयल डालें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1546069901-ba9599a7e63c",
    ],
    videoUrl: null,
  });

  await createDish({
    region: regionEurope.name,
    country: countryItaly.name,
    cuisine: cuisineNaples.name,
    difficulty: "Easy",
    cookTime: 25,
    isPopular: true,
    isVeg: true,
    name: {
      en: "Margherita Pizza",
      ta: "மார்கரிட்டா பிட்சா",
      ml: "മാർഗരീറ്റ പിസ്സ",
      hi: "मार्गेरिटा पिज्जा",
    },
    summary: {
      en: "Classic tomato, mozzarella, and basil pizza.",
      ta: "கிளாசிக் தக்காளி, மோசரெல்லா, துளசி பிட்சா.",
      ml: "ടൊമാറ്റോ, മൊസറേള, ബേസിൽ ഉള്ള ക്ലാസിക് പിസ്സ.",
      hi: "क्लासिक टमाटर, मोज़रेला और बेसिल पिज्जा।",
    },
    ingredients: [
      { en: "Pizza dough", ta: "பிட்சா மாவு", ml: "പിസ്സ ഡോ", hi: "पिज्जा आटा" },
      { en: "Tomato sauce", ta: "தக்காளி சாஸ்", ml: "ടൊമാറ്റോ സോസ്", hi: "टमाटर सॉस" },
      { en: "Mozzarella", ta: "மோசரெல்லா", ml: "മൊസറേള", hi: "मोज़रेला" },
    ],
    steps: [
      {
        en: "Stretch the dough and spread tomato sauce.",
        ta: "மாவை நீட்டி தக்காளி சாஸை பரப்பவும்.",
        ml: "ഡോ നീട്ടി ടൊമാറ്റോ സോസ് പരത്തുക.",
        hi: "आटे को फैलाकर टमाटर सॉस लगाएं।",
      },
      {
        en: "Add mozzarella and bake until golden.",
        ta: "மோசரெல்லாவை சேர்த்து பொன்னிறமாக வேகவைக்கவும்.",
        ml: "മൊസറേള ചേർത്ത് പൊൻ നിറമാകുന്നത് വരെ വേവിക്കുക.",
        hi: "मोज़रेला डालकर सुनहरा होने तक बेक करें।",
      },
    ],
    tips: [
      {
        en: "Use fresh basil after baking.",
        ta: "வேகிய பிறகு புதிய துளசியை சேர்க்கவும்.",
        ml: "ബേക്കിന് ശേഷം പുതിയ ബേസിൽ ചേർക്കുക.",
        hi: "बेक होने के बाद ताज़ा बेसिल डालें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1548365328-8b849e6f8f6b",
    ],
    videoUrl: "https://www.youtube.com/watch?v=sv3TXMSv6Lw",
  });

  await createDish({
    region: regionAmericas.name,
    country: countryMexico.name,
    cuisine: cuisineYucatan.name,
    difficulty: "Medium",
    cookTime: 40,
    isPopular: true,
    isVeg: false,
    name: {
      en: "Tacos al Pastor",
      ta: "டாகோஸ் அல் பாஸ்டர்",
      ml: "ടാക്കോസ് അൽ പാസ്റ്റർ",
      hi: "टाकोस अल पास्टोर",
    },
    summary: {
      en: "Spiced pork tacos with pineapple and onion.",
      ta: "அன்னாசி மற்றும் வெங்காயத்துடன் மசாலா பன்றி டாகோஸ்.",
      ml: "പൈനാപ്പിളും ഉള്ളിയും ചേർന്ന മസാല പോർക്ക് ടാക്കോസ്.",
      hi: "अनानास और प्याज के साथ मसालेदार पोर्क टाकोस।",
    },
    ingredients: [
      { en: "Pork", ta: "பன்றி இறைச்சி", ml: "പോർക്ക്", hi: "पोर्क" },
      { en: "Pineapple", ta: "அன்னாசி", ml: "പൈനാപ്പിൾ", hi: "अनानास" },
      { en: "Corn tortillas", ta: "மக்காச்சோளம் டோர்டில்லா", ml: "കോൺ ടോർട്ടില്ല", hi: "कॉर्न टॉर्टिला" },
    ],
    steps: [
      {
        en: "Marinate pork with spices and grill.",
        ta: "பன்றியை மசாலாவில் ஊறவைத்து கிரில் செய்யவும்.",
        ml: "പോർക്ക് മസാലയിൽ മാരിനേറ്റ് ചെയ്ത് ഗ്രിൽ ചെയ്യുക.",
        hi: "पोर्क को मसालों में मेरिनेट करके ग्रिल करें।",
      },
      {
        en: "Assemble tacos with pineapple and onion.",
        ta: "அன்னாசி, வெங்காயத்துடன் டாகோஸ் சேர்க்கவும்.",
        ml: "പൈനാപ്പിളും ഉള്ളിയും ചേർത്ത് ടാക്കോസ് ഒരുക്കുക.",
        hi: "अनानास और प्याज के साथ टाकोस तैयार करें।",
      },
    ],
    tips: [
      {
        en: "Serve with lime wedges.",
        ta: "எலுமிச்சை துண்டுகளுடன் பரிமாறவும்.",
        ml: "നാരങ്ങ കഷണങ്ങളോടെ സർവ് ചെയ്യുക.",
        hi: "नींबू के टुकड़ों के साथ परोसें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1600891964599-f61ba0e24092",
    ],
    videoUrl: "https://www.youtube.com/watch?v=Qj8-3r8jA4U",
  });

  await createDish({
    region: regionMiddleEast.name,
    country: countryLebanon.name,
    cuisine: cuisineLevant.name,
    difficulty: "Easy",
    cookTime: 20,
    isPopular: false,
    isVeg: true,
    name: {
      en: "Hummus Bowl",
      ta: "ஹம்மஸ் போல்",
      ml: "ഹമ്മസ് ബൗൾ",
      hi: "हम्मस बाउल",
    },
    summary: {
      en: "Creamy hummus topped with olive oil and herbs.",
      ta: "ஆலிவ் எண்ணெய் மற்றும் மூலிகைகளுடன் கிரீமி ஹம்மஸ்.",
      ml: "ഒലീവ് ഓയിൽ, ഇലകൾ ചേർന്ന ക്രീമി ഹമ്മസ്.",
      hi: "ऑलिव ऑयल और हर्ब्स के साथ क्रीमी हम्मस।",
    },
    ingredients: [
      { en: "Chickpeas", ta: "கடலை", ml: "കടല", hi: "चना" },
      { en: "Tahini", ta: "தஹினி", ml: "തഹിനി", hi: "तहिनी" },
      { en: "Olive oil", ta: "ஆலிவ் எண்ணெய்", ml: "ഓലീവ് ഓയിൽ", hi: "ऑलिव ऑयल" },
    ],
    steps: [
      {
        en: "Blend chickpeas with tahini and lemon.",
        ta: "கடலையை தஹினி மற்றும் எலுமிச்சையுடன் அரைக்கவும்.",
        ml: "കടലയും തഹിനിയും നാരങ്ങയും ചേർത്ത് ബ്ലെൻഡ് ചെയ്യുക.",
        hi: "चना, तहिनी और नींबू को ब्लेंड करें।",
      },
      {
        en: "Drizzle olive oil and serve.",
        ta: "ஆலிவ் எண்ணெயை ஊற்றி பரிமாறவும்.",
        ml: "ഓലീവ് ഓയിൽ ഒഴിച്ച് സർവ് ചെയ്യുക.",
        hi: "ऑलिव ऑयल डालकर परोसें।",
      },
    ],
    tips: [
      {
        en: "Add paprika for color.",
        ta: "நிறத்திற்காக பப்பரிகாவை சேர்க்கவும்.",
        ml: "നിറത്തിന് പപ്രിക്ക ചേർക്കുക.",
        hi: "रंग के लिए पप्रिका डालें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1505576391880-b3f9d713dc4f",
    ],
    videoUrl: "https://www.youtube.com/watch?v=0E6Y1gP1v4U",
  });

  await createDish({
    region: regionAfrica.name,
    country: countryNigeria.name,
    cuisine: cuisineLagos.name,
    difficulty: "Medium",
    cookTime: 50,
    isPopular: true,
    isVeg: false,
    name: {
      en: "Jollof Rice",
      ta: "ஜொலோஃப் அரிசி",
      ml: "ജൊലോഫ് അരി",
      hi: "जोलोफ राइस",
    },
    summary: {
      en: "Smoky tomato rice with spices.",
      ta: "மசாலாவுடன் புகை வாசனை கொண்ட தக்காளி அரிசி.",
      ml: "മസാലയോടെ സ്മോക്കി ടൊമാറ്റോ റൈസ്.",
      hi: "मसालों के साथ स्मोकी टमाटर चावल।",
    },
    ingredients: [
      { en: "Long grain rice", ta: "நீளமான அரிசி", ml: "ലോങ് ഗ്രെയ്ൻ അരി", hi: "लंबे दाने वाला चावल" },
      { en: "Tomatoes", ta: "தக்காளி", ml: "ടൊമാറ്റോ", hi: "टमाटर" },
      { en: "Pepper blend", ta: "மிளகாய் கலவை", ml: "മുളക് മിശ്രണം", hi: "मिर्च मिश्रण" },
    ],
    steps: [
      {
        en: "Cook tomato pepper base until thick.",
        ta: "தக்காளி மிளகாய் அடிப்படையை தடித்தாக வேக விடவும்.",
        ml: "ടൊമാറ്റോ മുളക് അടിസ്ഥാനം കട്ടിയാകുന്നതുവരെ വേവിക്കുക.",
        hi: "टमाटर-मिर्च बेस को गाढ़ा होने तक पकाएं।",
      },
      {
        en: "Add rice and simmer until done.",
        ta: "அரிசியை சேர்த்து வெந்துவர வரை மெதுவாக வேகவைக்கவும்.",
        ml: "അരി ചേർത്ത് പാകം ആകുന്നത് വരെ മന്ദമായി വേവിക്കുക.",
        hi: "चावल डालकर पकने तक धीमी आँच पर पकाएं।",
      },
    ],
    tips: [
      {
        en: "Let it rest before serving.",
        ta: "சர்வ் செய்வதற்கு முன் ஓய்வெடுக்க விடவும்.",
        ml: "സർവ് ചെയ്യുന്നതിനുമുമ്പ് വിശ്രമിപ്പിക്കുക.",
        hi: "परोसने से पहले थोड़ी देर रखें।",
      },
    ],
    images: [
      "https://images.unsplash.com/photo-1604908176997-125f25cc6f3d",
    ],
    videoUrl: "https://www.youtube.com/watch?v=QhsYpW8P2O0",
  });
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

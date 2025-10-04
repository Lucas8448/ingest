import { Asset } from 'react-native-image-picker';
import ReactNativeBlobUtil from 'react-native-blob-util';

const OPENAI_API_KEY = 'YOUR_OPENAI_API_KEY_HERE';

interface NutritionData {
  energy_kcal?: number;
  protein_g?: number;
  carbs_g?: number;
  fat_g?: number;
  fiber_g?: number;
  sugar_g?: number;
  saturated_fat_g?: number;
  monounsaturated_fat_g?: number;
  polyunsaturated_fat_g?: number;
  trans_fat_g?: number;
  cholesterol_mg?: number;

  sodium_mg?: number;
  potassium_mg?: number;
  calcium_mg?: number;
  iron_mg?: number;
  magnesium_mg?: number;
  phosphorus_mg?: number;
  zinc_mg?: number;
  copper_mg?: number;
  manganese_mg?: number;
  selenium_mcg?: number;
  iodine_mcg?: number;
  chromium_mcg?: number;
  molybdenum_mcg?: number;

  vitamin_a_mcg?: number;
  vitamin_c_mg?: number;
  vitamin_d_mcg?: number;
  vitamin_e_mg?: number;
  vitamin_k_mcg?: number;
  vitamin_b1_thiamin_mg?: number;
  vitamin_b2_riboflavin_mg?: number;
  vitamin_b3_niacin_mg?: number;
  vitamin_b5_pantothenic_acid_mg?: number;
  vitamin_b6_mg?: number;
  vitamin_b7_biotin_mcg?: number;
  vitamin_b9_folate_mcg?: number;
  vitamin_b12_mcg?: number;
  choline_mg?: number;

  description?: string;
  food_name?: string;
  serving_size?: string;

  [key: string]: any;
}

const toBase64 = async (uri: string, base64?: string): Promise<string> => {
  try {
    if (base64) {
      return `data:image/jpeg;base64,${base64}`;
    }

    const cleanUri = uri.replace('file://', '');
    const fileBase64 = await ReactNativeBlobUtil.fs.readFile(
      cleanUri,
      'base64',
    );
    return `data:image/jpeg;base64,${fileBase64}`;
  } catch (error) {
    console.error('Error converting to base64:', error);
    throw error;
  }
};

export const analyzeFood = async (
  photo: Asset,
  portionText: string,
): Promise<NutritionData> => {
  if (!photo.uri) {
    throw new Error('No photo URI provided');
  }

  const base64Image = await toBase64(photo.uri, photo.base64);

  const requestBody = {
    model: 'gpt-4.1-mini',
    messages: [
      {
        role: 'system',
        content:
          'You are a nutrition estimation expert. Analyze the food in the image and the portion size provided by the user. Return a comprehensive JSON object with nutritional information.\n\n' +
          'Include ALL of the following fields (use 0 if trace amounts or not applicable):\n' +
          'Macronutrients: energy_kcal, protein_g, carbs_g, fat_g, fiber_g, sugar_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g, trans_fat_g, cholesterol_mg\n' +
          'Minerals (mg unless noted): sodium_mg, potassium_mg, calcium_mg, iron_mg, magnesium_mg, phosphorus_mg, zinc_mg, copper_mg, manganese_mg, selenium_mcg, iodine_mcg, chromium_mcg, molybdenum_mcg\n' +
          'Vitamins: vitamin_a_mcg, vitamin_c_mg, vitamin_d_mcg, vitamin_e_mg, vitamin_k_mcg, vitamin_b1_thiamin_mg, vitamin_b2_riboflavin_mg, vitamin_b3_niacin_mg, vitamin_b5_pantothenic_acid_mg, vitamin_b6_mg, vitamin_b7_biotin_mcg, vitamin_b9_folate_mcg, vitamin_b12_mcg, choline_mg\n' +
          'Additional: food_name (name of the food), serving_size (estimated portion), description (brief description)\n\n' +
          'Be as accurate as possible based on the visual information and typical nutritional profiles of the identified food.',
      },
      {
        role: 'user',
        content: [
          {
            type: 'text',
            text: `Please analyze this food and estimate the nutrition for this portion: ${portionText}`,
          },
          {
            type: 'image_url',
            image_url: {
              url: base64Image,
            },
          },
        ],
      },
    ],
    response_format: { type: 'json_object' },
    max_tokens: 2000,
  };

  try {
    const response = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${OPENAI_API_KEY}`,
      },
      body: JSON.stringify(requestBody),
    });

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`OpenAI API error: ${response.status} - ${errorText}`);
    }

    const data = await response.json();

    if (!data.choices?.[0]?.message) {
      throw new Error('Invalid response from OpenAI API');
    }

    const nutritionData = JSON.parse(data.choices[0].message.content);
    return nutritionData;
  } catch (error) {
    console.error('Error analyzing food:', error);
    throw error;
  }
};

export const analyzeNutrition = async (uri: string): Promise<NutritionData> => {
  return analyzeFood({ uri } as Asset, '1 serving');
};

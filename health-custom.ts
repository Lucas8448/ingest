import { NativeModules } from 'react-native';

const { HealthKitBridge } = NativeModules;

export const initHealthKit = (): Promise<void> => {
  return new Promise((resolve, reject) => {
    console.log('🏥 Initializing HealthKit with custom bridge...');

    if (!HealthKitBridge) {
      reject(new Error('HealthKitBridge native module not found'));
      return;
    }

    HealthKitBridge.initHealthKit((error: string | null) => {
      if (error) {
        console.error('❌ Error initializing HealthKit:', error);
        reject(new Error(error));
      } else {
        console.log('✅ HealthKit ready');
        resolve();
      }
    });
  });
};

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

export const saveNutrition = (data: NutritionData): Promise<void> => {
  return new Promise((resolve, reject) => {
    if (!HealthKitBridge) {
      reject(new Error('HealthKitBridge not available'));
      return;
    }

    HealthKitBridge.saveNutrition(data, (error: string | null) => {
      if (error) {
        console.error('Failed to save:', error);
        reject(new Error(error));
      } else {
        console.log('✅ Saved to Apple Health');
        resolve();
      }
    });
  });
};

export const saveNutritionToHealthKit = saveNutrition;

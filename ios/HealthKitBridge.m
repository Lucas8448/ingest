#import "HealthKitBridge.h"
#import <HealthKit/HealthKit.h>
#import <React/RCTLog.h>

@implementation HealthKitBridge

RCT_EXPORT_MODULE();

- (HKHealthStore *)healthStore {
    static HKHealthStore *healthStore = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if ([HKHealthStore isHealthDataAvailable]) {
            healthStore = [[HKHealthStore alloc] init];
        }
    });
    return healthStore;
}

RCT_EXPORT_METHOD(initHealthKit:(RCTResponseSenderBlock)callback)
{
    if (![HKHealthStore isHealthDataAvailable]) {
        callback(@[@"HealthKit is not available on this device"]);
        return;
    }
    
    NSSet *writeDataTypes = [NSSet setWithObjects:
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryEnergyConsumed],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryProtein],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryCarbohydrates],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFatTotal],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFiber],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietarySugar],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFatSaturated],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFatMonounsaturated],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFatPolyunsaturated],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryCholesterol],
        
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietarySodium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryPotassium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryCalcium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryIron],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryMagnesium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryPhosphorus],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryZinc],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryCopper],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryManganese],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietarySelenium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryIodine],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryChromium],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryMolybdenum],
        
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminA],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminC],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminD],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminE],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminK],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryThiamin],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryRiboflavin],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryNiacin],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryPantothenicAcid],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminB6],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryBiotin],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryFolate],
        [HKObjectType quantityTypeForIdentifier:HKQuantityTypeIdentifierDietaryVitaminB12],
        nil];
    
    [[self healthStore] requestAuthorizationToShareTypes:writeDataTypes
                                               readTypes:nil
                                              completion:^(BOOL success, NSError *error) {
        if (!success || error) {
            callback(@[error.localizedDescription ?: @"Unknown error"]);
        } else {
            callback(@[[NSNull null]]);
        }
    }];
}

RCT_EXPORT_METHOD(saveNutrition:(NSDictionary *)data callback:(RCTResponseSenderBlock)callback)
{
    NSDate *now = [NSDate date];
    NSMutableArray *samples = [NSMutableArray array];
    
    #define ADD_SAMPLE(key, identifier, unit) \
        if (data[key]) { \
            HKQuantity *quantity = [HKQuantity quantityWithUnit:unit \
                                                    doubleValue:[data[key] doubleValue]]; \
            HKQuantityType *type = [HKQuantityType quantityTypeForIdentifier:identifier]; \
            HKQuantitySample *sample = [HKQuantitySample quantitySampleWithType:type \
                                                                       quantity:quantity \
                                                                      startDate:now \
                                                                        endDate:now]; \
            [samples addObject:sample]; \
        }
    
    ADD_SAMPLE(@"energy_kcal", HKQuantityTypeIdentifierDietaryEnergyConsumed, [HKUnit kilocalorieUnit])
    ADD_SAMPLE(@"protein_g", HKQuantityTypeIdentifierDietaryProtein, [HKUnit gramUnit])
    ADD_SAMPLE(@"carbs_g", HKQuantityTypeIdentifierDietaryCarbohydrates, [HKUnit gramUnit])
    ADD_SAMPLE(@"fat_g", HKQuantityTypeIdentifierDietaryFatTotal, [HKUnit gramUnit])
    ADD_SAMPLE(@"fiber_g", HKQuantityTypeIdentifierDietaryFiber, [HKUnit gramUnit])
    ADD_SAMPLE(@"sugar_g", HKQuantityTypeIdentifierDietarySugar, [HKUnit gramUnit])
    ADD_SAMPLE(@"saturated_fat_g", HKQuantityTypeIdentifierDietaryFatSaturated, [HKUnit gramUnit])
    ADD_SAMPLE(@"monounsaturated_fat_g", HKQuantityTypeIdentifierDietaryFatMonounsaturated, [HKUnit gramUnit])
    ADD_SAMPLE(@"polyunsaturated_fat_g", HKQuantityTypeIdentifierDietaryFatPolyunsaturated, [HKUnit gramUnit])
    ADD_SAMPLE(@"cholesterol_mg", HKQuantityTypeIdentifierDietaryCholesterol, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    
    ADD_SAMPLE(@"sodium_mg", HKQuantityTypeIdentifierDietarySodium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"potassium_mg", HKQuantityTypeIdentifierDietaryPotassium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"calcium_mg", HKQuantityTypeIdentifierDietaryCalcium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"iron_mg", HKQuantityTypeIdentifierDietaryIron, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"magnesium_mg", HKQuantityTypeIdentifierDietaryMagnesium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"phosphorus_mg", HKQuantityTypeIdentifierDietaryPhosphorus, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"zinc_mg", HKQuantityTypeIdentifierDietaryZinc, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"copper_mg", HKQuantityTypeIdentifierDietaryCopper, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"manganese_mg", HKQuantityTypeIdentifierDietaryManganese, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"selenium_mcg", HKQuantityTypeIdentifierDietarySelenium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"iodine_mcg", HKQuantityTypeIdentifierDietaryIodine, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"chromium_mcg", HKQuantityTypeIdentifierDietaryChromium, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"molybdenum_mcg", HKQuantityTypeIdentifierDietaryMolybdenum, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    
    ADD_SAMPLE(@"vitamin_a_mcg", HKQuantityTypeIdentifierDietaryVitaminA, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"vitamin_c_mg", HKQuantityTypeIdentifierDietaryVitaminC, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_d_mcg", HKQuantityTypeIdentifierDietaryVitaminD, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"vitamin_e_mg", HKQuantityTypeIdentifierDietaryVitaminE, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_k_mcg", HKQuantityTypeIdentifierDietaryVitaminK, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"vitamin_b1_thiamin_mg", HKQuantityTypeIdentifierDietaryThiamin, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_b2_riboflavin_mg", HKQuantityTypeIdentifierDietaryRiboflavin, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_b3_niacin_mg", HKQuantityTypeIdentifierDietaryNiacin, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_b5_pantothenic_acid_mg", HKQuantityTypeIdentifierDietaryPantothenicAcid, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_b6_mg", HKQuantityTypeIdentifierDietaryVitaminB6, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli])
    ADD_SAMPLE(@"vitamin_b7_biotin_mcg", HKQuantityTypeIdentifierDietaryBiotin, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"vitamin_b9_folate_mcg", HKQuantityTypeIdentifierDietaryFolate, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    ADD_SAMPLE(@"vitamin_b12_mcg", HKQuantityTypeIdentifierDietaryVitaminB12, [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro])
    
    #undef ADD_SAMPLE
    
    if (samples.count == 0) {
        callback(@[@"No nutrition data to save"]);
        return;
    }
    
    [[self healthStore] saveObjects:samples withCompletion:^(BOOL success, NSError *error) {
        if (!success || error) {
            callback(@[error.localizedDescription ?: @"Unknown error"]);
        } else {
            RCTLogInfo(@"Saved %lu nutrition samples to HealthKit", (unsigned long)samples.count);
            callback(@[[NSNull null]]);
        }
    }];
}

@end

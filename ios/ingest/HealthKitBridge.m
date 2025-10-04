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
    RCTLogInfo(@"🏥 initHealthKit called");
    
    if (![HKHealthStore isHealthDataAvailable]) {
        RCTLogError(@"❌ HealthKit is not available on this device");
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
    
    RCTLogInfo(@"🔐 Requesting HealthKit authorization for %lu nutrition types", (unsigned long)writeDataTypes.count);
    
    [[self healthStore] requestAuthorizationToShareTypes:writeDataTypes
                                               readTypes:nil
                                              completion:^(BOOL success, NSError *error) {
        if (!success || error) {
            RCTLogError(@"❌ HealthKit authorization failed: %@", error.localizedDescription);
            callback(@[error.localizedDescription ?: @"Unknown error"]);
        } else {
            RCTLogInfo(@"✅ HealthKit authorization granted for %lu types", (unsigned long)writeDataTypes.count);
            callback(@[[NSNull null]]);
        }
    }];
}

- (void)addSampleIfExists:(NSMutableArray *)samples
                     data:(NSDictionary *)data
                      key:(NSString *)key
               identifier:(HKQuantityTypeIdentifier)identifier
                     unit:(HKUnit *)unit
                startDate:(NSDate *)startDate
{
    if (data[key] && ![data[key] isEqual:[NSNull null]]) {
        double value = [data[key] doubleValue];
        if (value > 0) {
            HKQuantity *quantity = [HKQuantity quantityWithUnit:unit doubleValue:value];
            HKQuantityType *type = [HKQuantityType quantityTypeForIdentifier:identifier];
            HKQuantitySample *sample = [HKQuantitySample quantitySampleWithType:type
                                                                        quantity:quantity
                                                                       startDate:startDate
                                                                         endDate:startDate];
            [samples addObject:sample];
        }
    }
}

RCT_EXPORT_METHOD(saveNutrition:(NSDictionary *)data callback:(RCTResponseSenderBlock)callback)
{
    NSDate *now = [NSDate date];
    NSMutableArray *samples = [NSMutableArray array];
    
    HKUnit *kcalUnit = [HKUnit kilocalorieUnit];
    HKUnit *gramUnit = [HKUnit gramUnit];
    HKUnit *mgUnit = [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMilli];
    HKUnit *mcgUnit = [HKUnit gramUnitWithMetricPrefix:HKMetricPrefixMicro];
    
    [self addSampleIfExists:samples data:data key:@"energy_kcal" identifier:HKQuantityTypeIdentifierDietaryEnergyConsumed unit:kcalUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"protein_g" identifier:HKQuantityTypeIdentifierDietaryProtein unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"carbs_g" identifier:HKQuantityTypeIdentifierDietaryCarbohydrates unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"fat_g" identifier:HKQuantityTypeIdentifierDietaryFatTotal unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"fiber_g" identifier:HKQuantityTypeIdentifierDietaryFiber unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"sugar_g" identifier:HKQuantityTypeIdentifierDietarySugar unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"saturated_fat_g" identifier:HKQuantityTypeIdentifierDietaryFatSaturated unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"monounsaturated_fat_g" identifier:HKQuantityTypeIdentifierDietaryFatMonounsaturated unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"polyunsaturated_fat_g" identifier:HKQuantityTypeIdentifierDietaryFatPolyunsaturated unit:gramUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"cholesterol_mg" identifier:HKQuantityTypeIdentifierDietaryCholesterol unit:mgUnit startDate:now];
    
    [self addSampleIfExists:samples data:data key:@"sodium_mg" identifier:HKQuantityTypeIdentifierDietarySodium unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"potassium_mg" identifier:HKQuantityTypeIdentifierDietaryPotassium unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"calcium_mg" identifier:HKQuantityTypeIdentifierDietaryCalcium unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"iron_mg" identifier:HKQuantityTypeIdentifierDietaryIron unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"magnesium_mg" identifier:HKQuantityTypeIdentifierDietaryMagnesium unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"phosphorus_mg" identifier:HKQuantityTypeIdentifierDietaryPhosphorus unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"zinc_mg" identifier:HKQuantityTypeIdentifierDietaryZinc unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"copper_mg" identifier:HKQuantityTypeIdentifierDietaryCopper unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"manganese_mg" identifier:HKQuantityTypeIdentifierDietaryManganese unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"selenium_mcg" identifier:HKQuantityTypeIdentifierDietarySelenium unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"iodine_mcg" identifier:HKQuantityTypeIdentifierDietaryIodine unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"chromium_mcg" identifier:HKQuantityTypeIdentifierDietaryChromium unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"molybdenum_mcg" identifier:HKQuantityTypeIdentifierDietaryMolybdenum unit:mcgUnit startDate:now];
    
    [self addSampleIfExists:samples data:data key:@"vitamin_a_mcg" identifier:HKQuantityTypeIdentifierDietaryVitaminA unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_c_mg" identifier:HKQuantityTypeIdentifierDietaryVitaminC unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_d_mcg" identifier:HKQuantityTypeIdentifierDietaryVitaminD unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_e_mg" identifier:HKQuantityTypeIdentifierDietaryVitaminE unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_k_mcg" identifier:HKQuantityTypeIdentifierDietaryVitaminK unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b1_thiamin_mg" identifier:HKQuantityTypeIdentifierDietaryThiamin unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b2_riboflavin_mg" identifier:HKQuantityTypeIdentifierDietaryRiboflavin unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b3_niacin_mg" identifier:HKQuantityTypeIdentifierDietaryNiacin unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b5_pantothenic_acid_mg" identifier:HKQuantityTypeIdentifierDietaryPantothenicAcid unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b6_mg" identifier:HKQuantityTypeIdentifierDietaryVitaminB6 unit:mgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b7_biotin_mcg" identifier:HKQuantityTypeIdentifierDietaryBiotin unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b9_folate_mcg" identifier:HKQuantityTypeIdentifierDietaryFolate unit:mcgUnit startDate:now];
    [self addSampleIfExists:samples data:data key:@"vitamin_b12_mcg" identifier:HKQuantityTypeIdentifierDietaryVitaminB12 unit:mcgUnit startDate:now];
    
    if (samples.count == 0) {
        callback(@[@"No nutrition data provided"]);
        return;
    }
    
    [[self healthStore] saveObjects:samples withCompletion:^(BOOL success, NSError *error) {
        if (!success || error) {
            callback(@[error.localizedDescription ?: @"Unknown error"]);
        } else {
            RCTLogInfo(@"✅ Saved %lu nutrition samples to HealthKit", (unsigned long)samples.count);
            callback(@[[NSNull null]]);
        }
    }];
}

@end

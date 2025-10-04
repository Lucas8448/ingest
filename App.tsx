import React, { useState } from 'react';
import {
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
  Image,
  ActivityIndicator,
  TextInput,
  KeyboardAvoidingView,
  Platform,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { captureImage } from './camera';
import { analyzeNutrition } from './openai';
import { initHealthKit, saveNutritionToHealthKit } from './health-custom';

function App(): React.JSX.Element {
  const [imageUri, setImageUri] = useState<string | null>(null);
  const [nutritionData, setNutritionData] = useState<any>(null);
  const [loading, setLoading] = useState(false);
  const [status, setStatus] = useState('');
  const [description, setDescription] = useState('');

  const handleCapturePhoto = async () => {
    try {
      const uri = await captureImage();
      setImageUri(uri);
      setNutritionData(null);
      setStatus('');
    } catch (error: any) {
      setStatus(`❌ Error: ${error.message}`);
    }
  };

  const handleAnalyzeAndSave = async () => {
    if (!imageUri) {
      setStatus('❌ Please capture a photo first');
      return;
    }

    try {
      setLoading(true);
      setStatus('🔍 Analyzing nutrition...');

      const nutrition = await analyzeNutrition(imageUri);

      if (description.trim()) {
        nutrition.description = description.trim();
      }

      setNutritionData(nutrition);
      setStatus('💾 Saving to HealthKit...');

      await saveNutritionToHealthKit(nutrition);
      setStatus('✅ Successfully logged to Apple Health!');
      setLoading(false);
    } catch (error: any) {
      setStatus(`❌ Error: ${error.message}`);
      setLoading(false);
    }
  };

  const requestPermissions = async () => {
    try {
      await initHealthKit();
    } catch (error: any) {
      setStatus(`❌ HealthKit error: ${error.message}`);
    }
  };

  React.useEffect(() => {
    requestPermissions();
  }, []);

  return (
    <SafeAreaView style={styles.container} edges={['top', 'bottom']}>
      <StatusBar barStyle="light-content" />
      <KeyboardAvoidingView
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
        style={styles.keyboardView}
      >
        <ScrollView
          contentInsetAdjustmentBehavior="automatic"
          style={styles.scrollView}
          contentContainerStyle={styles.scrollContent}
        >
          <View style={styles.content}>
            <Text style={styles.title}>🍎 ingest</Text>
            <Text style={styles.subtitle}>AI-powered nutrition tracking</Text>

            {/* Camera Preview / Captured Image */}
            <View style={styles.cameraContainer}>
              {imageUri ? (
                <Image
                  source={{ uri: imageUri }}
                  style={styles.capturedImage}
                />
              ) : (
                <View style={styles.cameraPlaceholder}>
                  <Text style={styles.cameraIcon}>📷</Text>
                  <Text style={styles.cameraText}>
                    Tap capture to take a photo
                  </Text>
                </View>
              )}
            </View>

            {/* Capture Button */}
            <TouchableOpacity
              style={styles.captureButton}
              onPress={handleCapturePhoto}
              activeOpacity={0.8}
            >
              <View style={styles.captureButtonInner}>
                <Text style={styles.captureButtonIcon}>📸</Text>
                <Text style={styles.captureButtonText}>
                  {imageUri ? 'Retake Photo' : 'Capture Photo'}
                </Text>
              </View>
            </TouchableOpacity>

            {/* Description Input */}
            <View style={styles.inputContainer}>
              <TextInput
                style={styles.textInput}
                placeholder="Add description (optional)"
                placeholderTextColor="rgba(255, 255, 255, 0.4)"
                value={description}
                onChangeText={setDescription}
                multiline
                maxLength={200}
              />
            </View>

            {/* Status Message */}
            {status ? (
              <View style={styles.statusContainer}>
                <Text style={styles.status}>{status}</Text>
              </View>
            ) : null}

            {/* Send Button */}
            {imageUri && (
              <TouchableOpacity
                style={[styles.sendButton, loading && styles.buttonDisabled]}
                onPress={handleAnalyzeAndSave}
                disabled={loading}
                activeOpacity={0.8}
              >
                <View style={styles.sendButtonInner}>
                  {loading ? (
                    <ActivityIndicator color="#fff" size="large" />
                  ) : (
                    <>
                      <Text style={styles.sendButtonIcon}>🚀</Text>
                      <Text style={styles.sendButtonText}>Analyze & Save</Text>
                    </>
                  )}
                </View>
              </TouchableOpacity>
            )}

            {/* Nutrition Data Display */}
            {nutritionData && (
              <ScrollView style={styles.nutritionCard}>
                <Text style={styles.nutritionTitle}>
                  {nutritionData.food_name || 'Nutrition Analysis'}
                </Text>
                {nutritionData.serving_size && (
                  <Text style={styles.servingSize}>
                    📏 Serving: {nutritionData.serving_size}
                  </Text>
                )}

                {/* Macronutrients */}
                <Text style={styles.sectionTitle}>Macronutrients</Text>
                <Text style={styles.nutritionItem}>
                  🔥 Calories: {nutritionData.energy_kcal || 0} kcal
                </Text>
                <Text style={styles.nutritionItem}>
                  🥩 Protein: {nutritionData.protein_g || 0}g
                </Text>
                <Text style={styles.nutritionItem}>
                  🍞 Carbs: {nutritionData.carbs_g || 0}g
                </Text>
                <Text style={styles.nutritionItem}>
                  🥑 Fat: {nutritionData.fat_g || 0}g
                </Text>
                {nutritionData.fiber_g ? (
                  <Text style={styles.nutritionItem}>
                    🌾 Fiber: {nutritionData.fiber_g}g
                  </Text>
                ) : null}
                {nutritionData.sugar_g ? (
                  <Text style={styles.nutritionItem}>
                    🍯 Sugar: {nutritionData.sugar_g}g
                  </Text>
                ) : null}

                {/* Minerals */}
                {nutritionData.sodium_mg ||
                nutritionData.potassium_mg ||
                nutritionData.calcium_mg ? (
                  <>
                    <Text style={styles.sectionTitle}>Minerals</Text>
                    {nutritionData.sodium_mg ? (
                      <Text style={styles.nutritionItem}>
                        🧂 Sodium: {nutritionData.sodium_mg}mg
                      </Text>
                    ) : null}
                    {nutritionData.potassium_mg ? (
                      <Text style={styles.nutritionItem}>
                        � Potassium: {nutritionData.potassium_mg}mg
                      </Text>
                    ) : null}
                    {nutritionData.calcium_mg ? (
                      <Text style={styles.nutritionItem}>
                        � Calcium: {nutritionData.calcium_mg}mg
                      </Text>
                    ) : null}
                    {nutritionData.iron_mg ? (
                      <Text style={styles.nutritionItem}>
                        ⚙️ Iron: {nutritionData.iron_mg}mg
                      </Text>
                    ) : null}
                  </>
                ) : null}

                {/* Vitamins */}
                {nutritionData.vitamin_a_mcg ||
                nutritionData.vitamin_c_mg ||
                nutritionData.vitamin_d_mcg ? (
                  <>
                    <Text style={styles.sectionTitle}>Vitamins</Text>
                    {nutritionData.vitamin_a_mcg ? (
                      <Text style={styles.nutritionItem}>
                        🥕 Vitamin A: {nutritionData.vitamin_a_mcg}mcg
                      </Text>
                    ) : null}
                    {nutritionData.vitamin_c_mg ? (
                      <Text style={styles.nutritionItem}>
                        🍊 Vitamin C: {nutritionData.vitamin_c_mg}mg
                      </Text>
                    ) : null}
                    {nutritionData.vitamin_d_mcg ? (
                      <Text style={styles.nutritionItem}>
                        ☀️ Vitamin D: {nutritionData.vitamin_d_mcg}mcg
                      </Text>
                    ) : null}
                  </>
                ) : null}

                {nutritionData.description ? (
                  <View style={styles.descriptionContainer}>
                    <Text style={styles.descriptionText}>
                      📝 {nutritionData.description}
                    </Text>
                  </View>
                ) : null}
              </ScrollView>
            )}
          </View>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000',
  },
  keyboardView: {
    flex: 1,
  },
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    flexGrow: 1,
  },
  content: {
    padding: 24,
    paddingBottom: 40,
  },
  title: {
    fontSize: 36,
    fontWeight: '900',
    textAlign: 'center',
    marginTop: 20,
    marginBottom: 8,
    color: '#fff',
    letterSpacing: -1,
  },
  subtitle: {
    fontSize: 16,
    textAlign: 'center',
    marginBottom: 32,
    color: 'rgba(255, 255, 255, 0.6)',
    fontWeight: '500',
  },
  cameraContainer: {
    width: '100%',
    aspectRatio: 4 / 3,
    borderRadius: 24,
    overflow: 'hidden',
    marginBottom: 20,
    backgroundColor: 'rgba(255, 255, 255, 0.05)',
    borderWidth: 2,
    borderColor: 'rgba(255, 255, 255, 0.1)',
  },
  capturedImage: {
    width: '100%',
    height: '100%',
  },
  cameraPlaceholder: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'rgba(100, 210, 255, 0.05)',
  },
  cameraIcon: {
    fontSize: 72,
    marginBottom: 16,
    opacity: 0.6,
  },
  cameraText: {
    fontSize: 16,
    color: 'rgba(255, 255, 255, 0.5)',
    fontWeight: '600',
  },
  captureButton: {
    marginBottom: 16,
    borderRadius: 20,
    overflow: 'hidden',
    backgroundColor: 'rgba(255, 255, 255, 0.1)',
    borderWidth: 1.5,
    borderColor: 'rgba(255, 255, 255, 0.2)',
  },
  captureButtonInner: {
    paddingVertical: 16,
    paddingHorizontal: 24,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 10,
  },
  captureButtonIcon: {
    fontSize: 24,
  },
  captureButtonText: {
    color: '#fff',
    fontSize: 18,
    fontWeight: '700',
    letterSpacing: -0.3,
  },
  inputContainer: {
    marginBottom: 16,
    borderRadius: 20,
    overflow: 'hidden',
    backgroundColor: 'rgba(255, 255, 255, 0.08)',
    borderWidth: 1.5,
    borderColor: 'rgba(255, 255, 255, 0.15)',
  },
  textInput: {
    paddingVertical: 16,
    paddingHorizontal: 20,
    fontSize: 16,
    color: '#fff',
    minHeight: 60,
    maxHeight: 120,
    fontWeight: '500',
  },
  statusContainer: {
    backgroundColor: 'rgba(100, 210, 255, 0.15)',
    padding: 16,
    borderRadius: 16,
    marginBottom: 16,
    borderWidth: 1,
    borderColor: 'rgba(100, 210, 255, 0.3)',
  },
  status: {
    fontSize: 15,
    textAlign: 'center',
    color: '#fff',
    fontWeight: '600',
  },
  sendButton: {
    marginBottom: 24,
    borderRadius: 24,
    overflow: 'hidden',
    backgroundColor: 'rgba(100, 210, 255, 0.2)',
    borderWidth: 2,
    borderColor: 'rgba(100, 210, 255, 0.4)',
    shadowColor: '#64D2FF',
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.5,
    shadowRadius: 20,
  },
  sendButtonInner: {
    paddingVertical: 20,
    paddingHorizontal: 32,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 12,
  },
  sendButtonIcon: {
    fontSize: 28,
  },
  sendButtonText: {
    color: '#fff',
    fontSize: 20,
    fontWeight: '800',
    letterSpacing: -0.5,
  },
  buttonDisabled: {
    opacity: 0.5,
    shadowOpacity: 0.1,
  },
  nutritionCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.08)',
    padding: 24,
    borderRadius: 24,
    marginBottom: 24,
    maxHeight: 420,
    borderWidth: 1,
    borderColor: 'rgba(255, 255, 255, 0.15)',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.4,
    shadowRadius: 16,
  },
  nutritionTitle: {
    fontSize: 24,
    fontWeight: '800',
    marginBottom: 12,
    color: '#fff',
    letterSpacing: -0.5,
  },
  servingSize: {
    fontSize: 15,
    marginBottom: 20,
    color: 'rgba(255, 255, 255, 0.6)',
    fontWeight: '500',
  },
  sectionTitle: {
    fontSize: 19,
    fontWeight: '700',
    marginTop: 20,
    marginBottom: 12,
    color: '#64D2FF',
    letterSpacing: -0.3,
  },
  nutritionItem: {
    fontSize: 16,
    marginBottom: 8,
    color: 'rgba(255, 255, 255, 0.85)',
    fontWeight: '500',
  },
  descriptionContainer: {
    marginTop: 20,
    paddingTop: 20,
    borderTopWidth: 1,
    borderTopColor: 'rgba(255, 255, 255, 0.15)',
  },
  descriptionText: {
    fontSize: 15,
    color: 'rgba(255, 255, 255, 0.7)',
    fontWeight: '500',
    fontStyle: 'italic',
  },
});

export default App;

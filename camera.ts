import { launchCamera, Asset } from 'react-native-image-picker';

export const takePhoto = async (): Promise<Asset> => {
  return new Promise((resolve, reject) => {
    launchCamera(
      {
        mediaType: 'photo',
        quality: 0.8,
        includeBase64: true,
        saveToPhotos: false,
      },
      response => {
        if (response.didCancel) {
          reject(new Error('User cancelled photo capture'));
          return;
        }

        if (response.errorCode) {
          reject(new Error(response.errorMessage || 'Unknown error'));
          return;
        }

        if (response.assets && response.assets.length > 0) {
          resolve(response.assets[0]);
        } else {
          reject(new Error('No photo captured'));
        }
      },
    );
  });
};

export const captureImage = async (): Promise<string> => {
  const asset = await takePhoto();
  if (!asset.uri) {
    throw new Error('No URI in captured image');
  }
  return asset.uri;
};

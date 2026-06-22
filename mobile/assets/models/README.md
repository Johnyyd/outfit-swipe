# ML Models

Place your TFLite model files here:

- `clothing_model.tflite` - Main clothing detection model
- `color_model.tflite` - Color classification model (optional)

## Training Your Own Model

1. Collect labeled clothing images
2. Use TensorFlow/Keras to train
3. Convert to TFLite format:
   ```python
   converter = tf.lite.TFLiteConverter.from_saved_model('model')
   tflite_model = converter.convert()
   with open('clothing_model.tflite', 'wb') as f:
       f.write(tflite_model)
   ```

## Recommended Datasets

- DeepFashion
- Fashion-MNIST
- Clothing1M

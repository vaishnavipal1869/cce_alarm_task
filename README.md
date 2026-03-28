# 📸 Face Detection Alarm (task completion)

Hi everyone! I'm **Vaishnavi**, a 3rd-year B.Tech student at AKTU. This project is my implementation for the Face Detection Alarm task. 

The idea is simple: The app starts an alarm/vibration and it won't stop until the camera detects a smile on your face. 

### 🚀 How it works
I used the `google_mlkit_face_detection` package to handle the real-time camera stream. 
* If the `smilingProbability` is low, the alarm stays active.
* Once you smile, the alarm stops instantly.

### 🛠️ Challenges I faced (and fixed!)
Testing on a real Android phone was tricky. I noticed the camera feed was rotated 270°, which made the ML Kit fail to recognize faces. I fixed this by manually swapping the image width and height in the metadata to match the sensor's orientation.

I also tuned the sensitivity threshold to **0.3**. This makes the app work better in different lighting conditions (like my hostel room!) without needing a perfect "wide" smile.

### 📦 Quick Setup
1. Clone this repo.
2. Run `flutter pub get` to get all the packages.
3. Connect your Android device and run `flutter run`.
4. **Pro-tip:** Stand in a well-lit area so the ML Kit can easily pick up your facial features!

### 💡 My Learnings
This project was a great way to learn how Flutter interacts with mobile hardware. Handling real-time image streams and debugging sensor rotation issues gave me a lot of confidence in working with mobile ML.


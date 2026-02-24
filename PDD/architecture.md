# NeuroFocus Architecture Diagram

## System Components

### 1. Mobile Frontend (Flutter)
- **UI Layer**: Splash, Dashboard, Live Mode, Analytics.
- **Provider State Management**: Syncs AI data with the UI.
- **Camera Service**: Manages front camera stream.

### 2. AI Processing Engine (Local)
- **MediaPipe Face Mesh**: Generates 468+ facial landmarks in real-time.
- **EAR Module**: Calculates Eye Aspect Ratio for blink and closure detection.
- **Head Pose Estimator**: Uses SolvePnP logic to detect drooping or distraction.
- **Rule Engine**: Maps raw metrics (EAR, Pitch, Yaw) to a Fatigue Score (0-100).

### 3. Data Storage (SQLite)
- **Session Logs**: Persists study time, fatigue levels, and productivity scores.
- **Local Privacy**: No biometric data is stored or uploaded.

## Data Flow
1. **Input**: Front camera captures video at 20+ FPS.
2. **Detection**: MediaPipe extracts facial mesh points.
3. **Calculation**: 
   - $EAR = (dist(p2, p6) + dist(p3, p5)) / (2 * dist(p1, p4))$
   - Head Pose via 2D/3D projection.
4. **Classification**: 
   - Score < 30: green (Alert)
   - Score 30-70: yellow (Moderate)
   - Score > 70: red (Fatigued)
5. **Action**: Smart timer adjusts break triggers based on the score.

## Security & Privacy
- **On-Device Only**: Video stream processed in memory, never saved.
- **Biometric Privacy**: Only derived scores and session durations are saved.

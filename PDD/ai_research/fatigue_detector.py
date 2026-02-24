import cv2
import mediapipe as mp
import numpy as np
import time

class FatigueDetector:
    def __init__(self):
        self.mp_face_mesh = mp.solutions.face_mesh
        self.face_mesh = self.mp_face_mesh.FaceMesh(
            max_num_faces=1,
            refine_landmarks=True,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )
        self.mp_drawing = mp.solutions.drawing_utils
        
        # EAR Indices
        self.LEFT_EYE = [33, 160, 158, 133, 153, 144]
        self.RIGHT_EYE = [362, 385, 387, 263, 373, 380]
        
        # Counters
        self.blink_count = 0
        self.eye_closed_start = None
        self.fatigue_score = 0
        
    def calculate_ear(self, landmarks, eye_indices):
        # Vertical distances
        v1 = np.linalg.norm(np.array(landmarks[eye_indices[1]]) - np.array(landmarks[eye_indices[5]]))
        v2 = np.linalg.norm(np.array(landmarks[eye_indices[2]]) - np.array(landmarks[eye_indices[4]]))
        # Horizontal distance
        h = np.linalg.norm(np.array(landmarks[eye_indices[0]]) - np.array(landmarks[eye_indices[3]]))
        
        ear = (v1 + v2) / (2.0 * h)
        return ear

    def get_head_pose(self, landmarks, img_w, img_h):
        # 3D model points
        model_points = np.array([
            (0.0, 0.0, 0.0),             # Nose tip
            (0.0, -330.0, -65.0),        # Chin
            (-225.0, 170.0, -135.0),     # Left eye left corner
            (225.0, 170.0, -135.0),      # Right eye right corner
            (-150.0, -150.0, -125.0),    # Left Mouth corner
            (150.0, -150.0, -125.0)      # Right mouth corner
        ])

        # 2D image points from landmarks
        # MediaPipe indices: Nose(1), Chin(199), L-Eye(33), R-Eye(263), L-Mouth(61), R-Mouth(291)
        image_points = np.array([
            (landmarks[1][0] * img_w, landmarks[1][1] * img_h),
            (landmarks[199][0] * img_w, landmarks[199][1] * img_h),
            (landmarks[33][0] * img_w, landmarks[33][1] * img_h),
            (landmarks[263][0] * img_w, landmarks[263][1] * img_h),
            (landmarks[61][0] * img_w, landmarks[61][1] * img_h),
            (landmarks[291][0] * img_w, landmarks[291][1] * img_h)
        ], dtype="double")

        # Camera internals
        focal_length = img_w
        center = (img_w / 2, img_h / 2)
        camera_matrix = np.array(
            [[focal_length, 0, center[0]],
             [0, focal_length, center[1]],
             [0, 0, 1]], dtype="double"
        )

        dist_coeffs = np.zeros((4, 1)) # Assuming no lens distortion
        (success, rotation_vector, translation_vector) = cv2.solvePnP(model_points, image_points, camera_matrix, dist_coeffs, flags=cv2.SOLVEPNP_ITERATIVE)

        return rotation_vector, translation_vector

    def analyze_frame(self, frame):
        img_h, img_w, _ = frame.shape
        results = self.face_mesh.process(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
        
        status = "Active"
        
        if results.multi_face_landmarks:
            for face_landmarks in results.multi_face_landmarks:
                landmarks = [(lm.x, lm.y, lm.z) for lm in face_landmarks.landmark]
                
                # EAR Analysis
                left_ear = self.calculate_ear(landmarks, self.LEFT_EYE)
                right_ear = self.calculate_ear(landmarks, self.RIGHT_EYE)
                avg_ear = (left_ear + right_ear) / 2.0
                
                if avg_ear < 0.2:
                    if self.eye_closed_start is None:
                        self.eye_closed_start = time.time()
                    duration = time.time() - self.eye_closed_start
                    if duration > 1.0: # Closed for more than 1 sec
                        status = "Drowsy/Fatigued"
                        self.fatigue_score = min(100, self.fatigue_score + 1)
                else:
                    if self.eye_closed_start is not None:
                        self.blink_count += 1
                        self.eye_closed_start = None
                    self.fatigue_score = max(0, self.fatigue_score - 0.1)
                
                # Head Pose
                rv, tv = self.get_head_pose(landmarks, img_w, img_h)
                pitch = rv[0][0] * (180/np.pi)
                if pitch > 15: # Head drooping
                    status = "Head Drooping"
                    self.fatigue_score = min(100, self.fatigue_score + 2)
                    
        return status, self.fatigue_score, self.blink_count

# Test script
if __name__ == "__main__":
    cap = cv2.VideoCapture(0)
    detector = FatigueDetector()
    
    while cap.isOpened():
        success, frame = cap.read()
        if not success: break
        
        status, score, blinks = detector.analyze_frame(frame)
        cv2.putText(frame, f"Status: {status}", (20, 50), cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 0, 255), 2)
        cv2.putText(frame, f"Score: {int(score)}", (20, 100), cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 2)
        
        cv2.imshow('NeuroFocus AI Test', frame)
        if cv2.waitKey(5) & 0xFF == 27: break
        
    cap.release()

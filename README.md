# TurtleBot3 Gesture Control

Control a TurtleBot3 in Gazebo with hand gestures from your webcam. Uses ROS 2 Humble, OpenCV, and MediaPipe.

## How it works

```
[Webcam] → OpenCV → MediaPipe Hands → gesture logic
        → geometry_msgs/Twist → /cmd_vel → Gazebo diff-drive → TurtleBot3
```

A ROS 2 Python node (`gesture_controller`) reads webcam frames at 10 Hz, runs MediaPipe hand-landmark detection, classifies the gesture from finger states, and publishes a `Twist` to `/cmd_vel`. Gazebo's diff-drive plugin subscribes to the topic and moves the robot.

## Gestures

| Gesture | Action | Twist |
|---|---|---|
| ✊ Fist | Move forward | `linear.x = 0.3` |
| 🖐 Open palm | Stop | zeros |
| ✌ Peace sign | Move backward | `linear.x = -0.2` |
| 👍 Thumb only | Turn right | `angular.z = -0.5` |
| ☝ Index only | Turn left | `angular.z = 0.5` |

Press `q` in the camera window to quit.

## Requirements

- Ubuntu 22.04
- ROS 2 Humble
- Gazebo Classic 11
- `turtlebot3_gazebo` package (`sudo apt install ros-humble-turtlebot3*`)
- USB webcam
- Python 3.10

## Python dependencies

Older MediaPipe is required (its newer releases dropped the `mp.solutions` API):

```bash
pip install "mediapipe==0.10.9" "opencv-python==4.9.0.80" "opencv-contrib-python==4.9.0.80" "numpy==1.26.4"
```

If `colcon build` fails with `canonicalize_version() got an unexpected keyword argument`:

```bash
pip install -U packaging
```

## Build

```bash
cd ~/turtlebot3_gesture_control-main
source /opt/ros/humble/setup.bash
colcon build
```

## Run

### One-shot script

```bash
export TURTLEBOT3_MODEL=burger
./run_gesture_turtlebot.sh
```

### Manual (separate terminals)

**Terminal 1 — Gazebo simulation:**
```bash
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
```

**Terminal 2 — Gesture controller:**
```bash
cd ~/turtlebot3_gesture_control-main
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run gesture_controller gesture_control
```

## Manual driving (without gestures)

**Interactive keyboard teleop:**
```bash
ros2 run turtlebot3_teleop teleop_keyboard
```

**One-shot commands** to `/cmd_vel`:
```bash
# Forward
ros2 topic pub -1 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.2}, angular: {z: 0.0}}"
# Backward
ros2 topic pub -1 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: -0.2}, angular: {z: 0.0}}"
# Turn left
ros2 topic pub -1 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.5}}"
# Turn right
ros2 topic pub -1 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: -0.5}}"
# Stop
ros2 topic pub -1 /cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"
```

TurtleBot3 Burger limits: linear ≤ 0.22 m/s, angular ≤ 2.84 rad/s.

## Configuration

Change the webcam index in `gesture_controller/gesture_control.py`:

```python
TARGET_CAMERA_INDEX = 0   # /dev/video0
```

List available cameras with `ls /dev/video*`.

## Project layout

```
gesture_controller/
├── __init__.py
└── gesture_control.py     # ROS 2 node: webcam → MediaPipe → /cmd_vel
package.xml                # ROS 2 (ament_python) manifest
setup.py                   # Console-script entry point
run_gesture_turtlebot.sh   # Launches Gazebo + the node
```

## Troubleshooting

- **`Could not connect to the new webcam`** — wrong index; check `ls /dev/video*` and edit `TARGET_CAMERA_INDEX`.
- **`module 'mediapipe' has no attribute 'solutions'`** — MediaPipe ≥ 0.10.10 removed the old API; downgrade to `0.10.9`.
- **`numpy.core.multiarray failed to import`** — NumPy 2.x conflict; pin to `numpy==1.26.4` and reinstall matching OpenCV wheels.
- **Gazebo GUI closes but robot still moves** — `gzserver` is still alive; kill with `pkill -f gzserver`.

## License

MIT

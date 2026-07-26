#!/bin/bash
# Launch TurtleBot3 in Gazebo + Gesture Controller
# Usage: ./run_gesture_turtlebot.sh [burger|waffle|waffle_pi]

TURTLEBOT3_MODEL=${1:-burger}
export TURTLEBOT3_MODEL

source /opt/ros/humble/setup.bash
source "$(dirname "$0")/install/setup.bash"

echo "=== Gesture Robot Controller for TurtleBot3 ==="
echo "Model: $TURTLEBOT3_MODEL"
echo ""
echo "Starting TurtleBot3 Gazebo simulation in background..."
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py &
GAZEBO_PID=$!

echo "Waiting 8 seconds for Gazebo to start..."
sleep 8

echo ""
echo "Starting Gesture Controller..."
echo "  - Fist          -> Move Forward"
echo "  - Open Palm     -> Stop"
echo "  - Peace Sign    -> Move Backward"
echo "  - Thumb Only    -> Turn Right"
echo "  - Index Finger  -> Turn Left"
echo "  - Press 'q' to quit"
echo ""

ros2 run gesture_controller gesture_control

# Cleanup
echo "Shutting down..."
kill $GAZEBO_PID 2>/dev/null
wait $GAZEBO_PID 2>/dev/null

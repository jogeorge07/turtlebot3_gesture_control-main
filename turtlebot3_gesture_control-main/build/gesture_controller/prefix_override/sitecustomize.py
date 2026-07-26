import sys
if sys.prefix == '/usr':
    sys.real_prefix = sys.prefix
    sys.prefix = sys.exec_prefix = '/home/george/turtlebot3_gesture_control-main/install/gesture_controller'

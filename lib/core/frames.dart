// Written by pack.py. Sizes are parts of the full square picture.
typedef Frames = ({int count, int full, double foot, double reach, double mid});

const frames = <String, Frames>{
  'cone': (count: 32, full: 640, foot: 0.328, reach: 0.697, mid: 0.051),
  'camera': (count: 32, full: 640, foot: 0.292, reach: 0.627, mid: -0.006),
  'marigold': (count: 32, full: 640, foot: 0.364, reach: 0.611, mid: 0.001),
  'dhol': (count: 32, full: 640, foot: 0.322, reach: 0.671, mid: -0.001),
  'dome': (count: 32, full: 640, foot: 0.264, reach: 0.606, mid: -0.001),
  'bangles': (count: 32, full: 640, foot: 0.317, reach: 0.674, mid: -0.001),
  'cone_big': (count: 1, full: 1400, foot: 0.329, reach: 0.698, mid: 0.051),
  'camera_big': (count: 1, full: 1400, foot: 0.292, reach: 0.627, mid: -0.006),
  'marigold_big': (count: 1, full: 1400, foot: 0.364, reach: 0.611, mid: 0.001),
  'dhol_big': (count: 1, full: 1400, foot: 0.323, reach: 0.670, mid: 0.000),
  'dome_big': (count: 1, full: 1400, foot: 0.265, reach: 0.606, mid: -0.000),
  'bangles_big': (count: 1, full: 1400, foot: 0.317, reach: 0.674, mid: -0.000),
  'boxin': (count: 1, full: 768, foot: 0.410, reach: 0.591, mid: 0.011),
  'boxfront': (count: 1, full: 768, foot: 0.410, reach: 0.587, mid: 0.011),
  'lid': (count: 1, full: 768, foot: 0.091, reach: 0.645, mid: 0.013),
  'ring': (count: 40, full: 727, foot: .5, reach: 1, mid: 0),
};

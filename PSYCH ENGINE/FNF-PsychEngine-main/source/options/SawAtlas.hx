package options;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import openfl.display.BitmapData;
import openfl.geom.Matrix;
import openfl.geom.Point;
import openfl.geom.Rectangle;

using StringTools;

//Builds the KB saw (attackv6 animations) at runtime from the Animate spritemap, piece by piece.
//The data of spritemap1.json and Animation.json is embedded below. The only other file is spritemap1.png, which is
//embedded inside the executable with this line in Project.xml (so no folder or file shows up in the compiled game):
//	<assets path="embed" embed="true" />
//(put the image in embed/spritemap1.png, next to Project.xml)
//Because every piece is drawn on its own, each one can be recolored exactly (Options > Saw Colors).
class SawAtlas
{
	public static inline var EMBEDDED_IMAGE:String = 'embed/spritemap1.png';	//Embedded in the executable (Project.xml)
	public static inline var SPRITEMAP_IMAGE:String = 'hazard/qt-port/saw/spritemap1';	//Fallback: normal images folder
	public static inline var FIRE_COUNT:Int = 25;
	public static inline var PREPARE_COUNT:Int = 12;
	public static inline var SHEET_W:Int = 4096;
	public static inline var SHEET_H:Int = 3853;

	//Part id => name (saved in ClientPrefs.sawColors by name)
	public static var PART_NAMES:Array<String> = ['', 'Disk', 'Blades', 'Spinning Blades', 'Stick 1', 'Stick 2', 'Stick 3', 'Stick 4', 'Ball 1', 'Ball 2', 'Ball 3', 'Mini Disk', 'Chain'];
	//Main gray of each part in the art: that gray becomes exactly the chosen color, darker/lighter pixels keep the shading
	static var PART_REF:Array<Float> = [128, 172, 222, 157, 128, 128, 128, 128, 170, 170, 170, 100, 1];
	public static var PREPARE_PARTS:Array<Int> = [1, 11, 2, 4, 5, 6, 8, 9, 12];
	public static var FIRE_PARTS:Array<Int> = [1, 11, 3, 4, 5, 6, 7, 8, 9, 10, 12];

	static inline var DISK_SPRITE:Int = 0;		//Sprite "0" of spritemap1 (the disk). Its center circle is the Mini Disk
	static inline var MINI_X:Float = 48.5;
	static inline var MINI_Y:Float = 42;
	static inline var MINI_RX:Float = 18;		//Ends inside the black outline of the screw
	static inline var MINI_RY:Float = 17;

	//spritemap1.json: x, y, w, h of sprites "0", "1", "2", "3", "4", "5", "6"
	static var SPRITE_RECTS:Array<Int> = [
		329, 9, 97, 92,
		9, 210, 168, 152,
		269, 201, 57, 43,
		269, 9, 52, 184,
		185, 280, 182, 58,
		9, 9, 188, 193,
		205, 9, 56, 263
	];

	//Per frame: first op, op count, x, y, width, height (in the built sheet), offset x, offset y, frame width, frame height
	//Frames 0-24 = kb_attack_animation_fire0000-0024, then kb_attack_animation_prepare0000-0011
	static var FRAMES:Array<Int> = [
		0, 9, 2368, 0, 652, 658, 1956, 12, 3387, 671,
		9, 9, 0, 0, 1032, 635, 1952, 5, 3387, 671,
		18, 9, 1034, 0, 1332, 334, 1968, 0, 3387, 671,
		27, 9, 2578, 2207, 1397, 237, 1981, 0, 3387, 671,
		36, 9, 0, 2469, 1400, 230, 1985, 1, 3387, 671,
		45, 9, 1402, 2692, 1401, 228, 1988, 1, 3387, 671,
		54, 9, 2567, 3200, 1412, 208, 1977, 1, 3387, 671,
		63, 9, 0, 2701, 1373, 228, 1680, 13, 3387, 671,
		72, 9, 2578, 2446, 1337, 244, 1400, 25, 3387, 671,
		81, 9, 1273, 2207, 1303, 260, 1137, 35, 3387, 671,
		90, 9, 0, 1937, 1271, 273, 891, 45, 3387, 671,
		99, 9, 2357, 1921, 1242, 284, 661, 55, 3387, 671,
		108, 9, 2357, 1623, 1214, 296, 449, 63, 3387, 671,
		117, 9, 1167, 1623, 1188, 306, 255, 71, 3387, 671,
		126, 9, 0, 1620, 1165, 315, 77, 78, 3387, 671,
		135, 9, 1034, 336, 1154, 319, -78, 82, 3387, 671,
		144, 9, 0, 657, 1154, 319, -210, 82, 3387, 671,
		153, 9, 1156, 657, 1154, 319, -327, 82, 3387, 671,
		162, 9, 2312, 660, 1154, 319, -428, 82, 3387, 671,
		171, 9, 1156, 1299, 1153, 319, -513, 82, 3387, 671,
		180, 9, 2311, 1302, 1153, 319, -583, 82, 3387, 671,
		189, 9, 0, 978, 1154, 319, -638, 82, 3387, 671,
		198, 9, 1156, 978, 1154, 319, -677, 82, 3387, 671,
		207, 9, 2312, 981, 1154, 319, -700, 82, 3387, 671,
		216, 9, 0, 1299, 1154, 319, -708, 82, 3387, 671,
		225, 7, 3162, 3410, 579, 416, 2, 321, 914, 748,
		232, 7, 2567, 3410, 593, 431, 46, 279, 914, 748,
		239, 7, 599, 3400, 592, 453, 86, 231, 914, 748,
		246, 7, 599, 2931, 592, 467, 126, 192, 914, 748,
		253, 7, 0, 2931, 597, 483, 160, 153, 914, 748,
		260, 7, 1973, 2922, 592, 497, 192, 117, 914, 748,
		267, 7, 1375, 2922, 596, 495, 221, 99, 914, 748,
		274, 7, 3423, 2692, 597, 506, 243, 69, 914, 748,
		281, 7, 2805, 2692, 616, 506, 251, 53, 914, 748,
		288, 7, 3468, 505, 611, 512, 263, 32, 914, 748,
		295, 7, 3468, 1019, 611, 511, 272, 21, 914, 748,
		302, 7, 3022, 0, 623, 503, 279, 19, 914, 748
	];

	//Per op (one piece drawn in a frame, from Animation.json): sprite, part id, a, b, c, d, tx, ty (tx/ty relative to the frame)
	static var OPS:Array<Float> = [
		4, 5, -1.27625, 0.72638, -0.64865, -0.94457, 340.3845, 180.6705,
		3, 4, 0.28251, 0.86827, -1.38589, 0.45066, 550.4, 68.51375,
		2, 8, 1.01069, -0.29373, 0.3906, 1.344, 290.234, 150.371,
		3, 6, -0.89011, -0.20385, 0.3256, -1.4206, 57.5075, 524.79625,
		2, 9, -0.26741, 1.01806, -1.3538, -0.3556, 120.984, 259.523,
		6, 7, 0.83631, 0.16915, -0.28834, 1.42832, 70.92205, 275.57585,
		2, 10, -0.26741, 1.01806, -1.3538, -0.3556, 120.984, 259.523,
		5, 3, 1, 0.003, -0.003, 1, 463.006, -0.076,
		0, 1, 1, 0.003, -0.003, 1, 504.85, 52.05,
		4, 5, -1.38735, 0.47985, -0.46428, -1.04715, 708.6215, 155.9945,
		3, 4, 0.16921, 0.89745, -1.43243, 0.26983, 927.185, 73.2825,
		2, 8, 1.04017, -0.16213, 0.2156, 1.3832, 658.632, 121.214,
		3, 6, -0.60252, -0.68664, 1.25746, -1.08323, 258.40875, 406.53625,
		2, 9, -0.92962, 0.75696, -0.8848, -1.085, 495.455, 205.779,
		6, 7, 0.59052, 0.61686, -1.2162, 1.1294, 305.7697, 313.3229,
		2, 10, -0.91909, 0.77065, -0.9002, -1.0724, 358.949, 326.616,
		5, 3, 1, 0.003, -0.003, 1, 843.406, 0.624,
		0, 1, 1, 0.003, -0.003, 1, 885.25, 52.75,
		4, 5, -1.43714, 0.29867, -0.32668, -1.09777, 994.576, 130.89,
		3, 4, 0.04085, 0.91249, -1.4564, 0.06494, 1223.385, 81.48325,
		2, 8, 1.0528, -0.01369, 0.0182, 1.4, 950.713, 91.029,
		3, 6, -0.16294, -0.89867, 1.80611, -0.30051, 440.688, 213.73725,
		2, 9, -1.30968, 0.18424, -0.1946, -1.386, 779.155, 160.066,
		6, 7, 0.23639, 0.82051, -1.76935, 0.46191, 458.50855, 172.55795,
		2, 10, -1.29284, 0.27478, -0.2898, -1.3692, 502.38, 208.559,
		5, 3, 1, 0.003, -0.003, 1, 1143.306, 0.324,
		0, 1, 1, 0.003, -0.003, 1, 1185.15, 52.45,
		4, 5, -1.44673, 0.25259, -0.29148, -1.10826, 1055.779, 124.517,
		3, 4, 0.00525, 0.91362, -1.4582, 0.00812, 1286.867, 84.0815,
		2, 8, 1.0528, 0.02737, -0.0364, 1.4, 1013.961, 82.99,
		3, 6, -0.07688, -0.91036, 1.84399, -0.12609, 489.62775, 169.58425,
		2, 9, -1.3339, 0.0579, -0.0616, -1.3986, 834.938, 148.589,
		6, 7, 0.1281, 0.84467, -1.8793, 0.22634, 490.7754, 133.13855,
		2, 10, -1.36443, 0.10317, -0.1064, -1.3958, 530.758, 174.587,
		5, 3, 1, 0.003, -0.003, 1, 1208.006, -0.076,
		0, 1, 1, 0.003, -0.003, 1, 1249.85, 52.05,
		4, 5, -1.44652, 0.25404, -0.2926, -1.108, 1058.3625, 124.9135,
		3, 4, 0.01072, 0.91345, -1.45792, 0.01686, 1289.2, 83.137,
		2, 8, 1.0528, 0.02106, -0.028, 1.4, 1016.33, 83.682,
		3, 6, -0.07094, -0.9106, 1.82096, -0.11443, 497.27675, 168.23525,
		2, 9, -1.31705, 0.04948, -0.0532, -1.3986, 838.259, 149.422,
		6, 7, 0.118, 0.8463, -1.90949, 0.20314, 499.00495, 131.6422,
		2, 10, -1.38548, 0.08633, -0.0882, -1.3972, 538.976, 173.587,
		5, 3, 1, 0.003, -0.003, 1, 1210.756, -0.226,
		0, 1, 1, 0.003, -0.003, 1, 1252.6, 51.9,
		4, 5, -1.44652, 0.25404, -0.2926, -1.108, 1059.8755, 126.0765,
		3, 4, 0.01437, 0.91333, -1.45774, 0.02269, 1290.534, 83.218,
		2, 8, 1.0528, 0.01684, -0.0224, 1.4, 1017.688, 84.854,
		3, 6, -0.06612, -0.91077, 1.80808, -0.10569, 501.6875, 167.87975,
		2, 9, -1.30758, 0.04316, -0.0462, -1.3986, 840.245, 150.703,
		6, 7, 0.11007, 0.84769, -1.92779, 0.18722, 504.56145, 131.3431,
		2, 10, -1.39812, 0.07475, -0.0742, -1.3986, 544.428, 173.643,
		5, 3, 1, 0.003, -0.003, 1, 1212.406, 0.324,
		0, 1, 1, 0.003, -0.003, 1, 1254.25, 52.45,
		4, 5, -1.4507, 0.22498, -0.27028, -1.11316, 1069.1095, 123.6545,
		3, 4, -0.00756, 0.91312, -1.45738, -0.01233, 1297.58725, 86.604,
		2, 8, 1.05175, 0.04211, -0.056, 1.3986, 1024.87, 81.688,
		3, 6, -0.0506, -0.91226, 1.80886, -0.0766, 501.0895, 155.88275,
		2, 9, -1.30758, 0.02211, -0.0224, -1.4, 839.749, 144.155,
		6, 7, 0.10075, 0.84843, -1.93017, 0.1654, 505.35005, 119.24835,
		2, 10, -1.39917, 0.05896, -0.0588, -1.3986, 544.757, 161.972,
		5, 3, 1, 0.003, -0.003, 1, 1222.506, 0.224,
		0, 1, 1, 0.003, -0.003, 1, 1264.35, 52.35,
		4, 5, -1.43802, 0.24242, -0.28186, -1.11007, 1031.663, 125.8185,
		3, 4, -0.00135, 0.91288, -1.44832, -0.00067, 1258.20675, 86.995,
		2, 8, 1.04543, 0.03369, -0.0462, 1.3986, 987.168, 84.261,
		3, 6, -0.06305, -0.91083, 1.74552, -0.10278, 478.95175, 165.47125,
		2, 9, -1.26231, 0.04106, -0.0434, -1.3986, 805.793, 148.84,
		6, 7, 0.11585, 0.8455, -1.84547, 0.2016, 482.35695, 128.8583,
		2, 10, -1.33916, 0.08528, -0.0882, -1.3958, 521.085, 170.787,
		5, 3, 0.993, -0.008, 0.008, 1, 1184.278, 1.436,
		0, 1, 0.993, -0.008, 0.008, 1, 1226.4, 53.1,
		4, 5, -1.42659, 0.25986, -0.29482, -1.10697, 996.5045, 127.3545,
		3, 4, 0.00487, 0.91359, -1.43925, 0.00957, 1221.02325, 86.96375,
		2, 8, 1.03911, 0.02632, -0.0364, 1.4, 951.663, 86.145,
		3, 6, -0.07464, -0.90945, 1.68514, -0.12604, 458.0345, 173.85725,
		2, 9, -1.21914, 0.0579, -0.063, -1.3972, 773.609, 152.868,
		6, 7, 0.1294, 0.84447, -1.7653, 0.23216, 460.6778, 137.28655,
		2, 10, -1.28231, 0.10739, -0.1148, -1.3958, 498.723, 178.622,
		5, 3, 0.987, -0.019, 0.019, 1, 1148.058, 1.848,
		0, 1, 0.987, -0.019, 0.019, 1, 1190.5, 53.05,
		4, 5, -1.41391, 0.27687, -0.30641, -1.10164, 963.031, 129.9705,
		3, 4, 0.01291, 0.91336, -1.4301, 0.02123, 1185.82075, 87.82275,
		2, 8, 1.0328, 0.0179, -0.0238, 1.4, 918.151, 89.186,
		3, 6, -0.0872, -0.90899, 1.62762, -0.14935, 438.54475, 183.38925,
		2, 9, -1.17808, 0.07475, -0.084, -1.3972, 743.392, 158.036,
		6, 7, 0.1422, 0.84179, -1.68813, 0.26109, 440.3205, 146.70625,
		2, 10, -1.22756, 0.12844, -0.14, -1.393, 477.695, 187.388,
		5, 3, 0.981, -0.029, 0.029, 1, 1114.14, 3.468,
		0, 1, 0.981, -0.029, 0.029, 1, 1156.85, 54.25,
		4, 5, -1.40393, 0.29576, -0.31963, -1.09829, 932.002, 131.657,
		3, 4, 0.01824, 0.91313, -1.42254, 0.03289, 1152.87, 88.02875,
		2, 8, 1.02753, 0.00948, -0.0154, 1.4, 886.6, 91.574,
		3, 6, -0.09894, -0.90676, 1.57453, -0.16966, 419.88375, 191.62775,
		2, 9, -1.14018, 0.08949, -0.1036, -1.3944, 714.828, 162.468,
		6, 7, 0.15514, 0.83845, -1.61532, 0.28412, 420.94745, 154.9903,
		2, 10, -1.17598, 0.14529, -0.1652, -1.3888, 457.736, 195.087,
		5, 3, 0.976, -0.038, 0.039, 0.999, 1081.98, 4.398,
		0, 1, 0.976, -0.038, 0.039, 0.999, 1125, 54.75,
		4, 5, -1.3927, 0.31174, -0.33147, -1.09545, 903.888, 133.0075,
		3, 4, 0.02634, 0.9129, -1.4163, 0.04454, 1123.422, 87.49775,
		2, 8, 1.02332, 0.00105, -0.0028, 1.4, 858.297, 93.225,
		3, 6, -0.10888, -0.90641, 1.52298, -0.18715, 404.013, 198.49575,
		2, 9, -1.10333, 0.10212, -0.1204, -1.3944, 689.339, 166.063,
		6, 7, 0.16662, 0.83611, -1.54996, 0.30286, 403.92285, 161.96525,
		2, 10, -1.12965, 0.15897, -0.1876, -1.386, 440.178, 201.606,
		5, 3, 0.97, -0.046, 0.047, 0.999, 1053.366, 4.534,
		0, 1, 0.97, -0.046, 0.047, 0.999, 1096.55, 54.55,
		4, 5, -1.38147, 0.32731, -0.34331, -1.09038, 876.778, 135.514,
		3, 4, 0.0335, 0.9127, -1.40864, 0.05474, 1094.89325, 88.4825,
		2, 8, 1.01806, -0.00632, 0.0084, 1.4, 831.18, 96.119,
		3, 6, -0.11985, -0.90518, 1.47721, -0.20313, 387.97825, 206.287,
		2, 9, -1.0707, 0.1137, -0.1386, -1.393, 664.771, 170.86,
		6, 7, 0.1782, 0.83382, -1.48751, 0.32016, 387.18575, 169.82595,
		2, 10, -1.08544, 0.17161, -0.21, -1.3832, 422.964, 209.039,
		5, 3, 0.965, -0.054, 0.056, 0.998, 1025.758, 6.072,
		0, 1, 0.965, -0.054, 0.056, 0.998, 1069.2, 55.7,
		4, 5, -1.37336, 0.34308, -0.35456, -1.08643, 851.3975, 136.915,
		3, 4, 0.03886, 0.91249, -1.40254, 0.06494, 1067.85625, 88.54025,
		2, 8, 1.01385, -0.01369, 0.0168, 1.4, 805.27, 98.086,
		3, 6, -0.13087, -0.90306, 1.43436, -0.2176, 372.497, 212.7065,
		2, 9, -1.04017, 0.12423, -0.1568, -1.3902, 641.302, 174.564,
		6, 7, 0.18907, 0.83163, -1.4295, 0.33454, 370.89225, 176.37815,
		2, 10, -1.04438, 0.18213, -0.231, -1.3804, 406.234, 215.22,
		5, 3, 0.961, -0.061, 0.063, 0.998, 999.562, 6.666,
		0, 1, 0.961, -0.061, 0.063, 0.998, 1043.2, 56,
		4, 5, -1.36235, 0.3574, -0.36529, -1.08273, 828.345, 138.8355,
		3, 4, 0.04511, 0.91229, -1.39493, 0.07514, 1043.5005, 88.909,
		2, 8, 1.00858, -0.02106, 0.0266, 1.4, 782.32, 100.364,
		3, 6, -0.13922, -0.90097, 1.39457, -0.23063, 359.18125, 219.08725,
		2, 9, -1.01174, 0.13371, -0.1708, -1.3874, 620.562, 178.502,
		6, 7, 0.19839, 0.82873, -1.37603, 0.34447, 356.6727, 182.77895,
		2, 10, -1.00648, 0.1895, -0.2492, -1.3762, 391.574, 221.29,
		5, 3, 0.956, -0.067, 0.07, 0.998, 976.258, 7.568,
		0, 1, 0.956, -0.067, 0.07, 0.998, 1020.05, 56.65,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.7735, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.23, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.613, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.081, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.874, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.14685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.834, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.6235, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.08, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.463, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 352.931, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.724, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 349.99685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.684, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.236, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.1, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.9745, 139.0045,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.479, 88.49575,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.862, 100.763,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.331, 221.42125,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 611.124, 179.745,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.39685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 385.084, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.586, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.45, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.7735, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.23, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.613, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.081, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.874, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.14685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.834, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.2235, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1031.68, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.063, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 352.531, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.324, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 349.59685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.284, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 964.836, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1008.7, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.2235, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1031.68, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.063, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 352.531, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.324, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 349.59685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.284, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 964.836, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1008.7, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.7735, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.23, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.613, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.081, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.874, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.14685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.834, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.9745, 139.0045,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.479, 88.49575,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.862, 100.763,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.331, 221.42125,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 611.124, 179.745,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.39685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 385.084, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.586, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.45, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.6235, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.08, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.463, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 352.931, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.724, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 349.99685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.684, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.236, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.1, 56.3,
		4, 5, -1.35839, 0.36446, -0.37035, -1.08032, 817.7735, 138.9985,
		3, 4, 0.04779, 0.91129, -1.39188, 0.07947, 1032.23, 88.49675,
		2, 8, 1.00648, -0.02421, 0.0308, 1.3986, 771.613, 100.764,
		3, 6, -0.14523, -0.90086, 1.3753, -0.23645, 353.081, 221.42225,
		2, 9, -0.99805, 0.13792, -0.1806, -1.3874, 610.874, 179.746,
		6, 7, 0.20267, 0.82769, -1.35079, 0.35021, 350.14685, 185.2583,
		2, 10, -0.98858, 0.19372, -0.2576, -1.3748, 384.834, 223.612,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.30287, 0.67533, -0.61072, -0.96862, 277.6905, 115.3395,
		3, 4, 0.02898, 0.91287, -1.457, 0.046, 510.6, 68.9,
		2, 8, 1.0528, 0, 0, 1.4, 237.85, 74.9,
		3, 6, -0.82754, 0.38539, -0.61488, -1.3209, 161.95375, 406.23625,
		2, 9, 0.41375, 0.96752, -1.2866, 0.5502, 49.249, 157.937,
		1, 2, 0.815, 0.58, -0.58, 0.815, 481.41, -24.205,
		0, 1, 0.815, 0.58, -0.58, 0.815, 488.35, 21.25,
		4, 5, -1.29871, 0.68363, -0.6169, -0.96484, 282.8165, 118.9675,
		3, 4, 0.0682, 0.91071, -1.45356, 0.10861, 513.48625, 62.05875,
		2, 8, 1.05175, -0.04527, 0.0602, 1.3986, 241.267, 79.781,
		3, 6, -0.86018, 0.30693, -0.48963, -1.37299, 141.2575, 423.29,
		2, 9, 0.32216, 1.00227, -1.3328, 0.4284, 52.084, 165.468,
		1, 2, 0.49486, 0.86882, -0.86882, 0.49486, 532.5378, -29.5937,
		0, 1, 0.865, 0.501, -0.501, 0.865, 485.45, 17.7,
		4, 5, -1.29476, 0.69048, -0.62196, -0.96132, 287.93, 131.82,
		3, 4, 0.10466, 0.90773, -1.44881, 0.16679, 516.25875, 65.00875,
		2, 8, 1.04964, -0.08738, 0.1162, 1.3958, 244.825, 93.629,
		3, 6, -0.88359, 0.23183, -0.36976, -1.41032, 122.56625, 447.00625,
		2, 9, 0.23477, 1.02648, -1.365, 0.3122, 55.893, 182.413,
		1, 2, 0.12552, 0.99199, -0.99199, 0.12552, 575.7156, -7.6639,
		0, 1, 0.906, 0.424, -0.424, 0.906, 483.4, 24.4,
		4, 5, -1.29226, 0.69754, -0.62728, -0.95891, 289.268, 138.635,
		3, 4, 0.13741, 0.90303, -1.44133, 0.21906, 514.80375, 63.16375,
		2, 8, 1.04543, -0.12528, 0.1666, 1.3902, 244.677, 101.579,
		3, 6, -0.89863, 0.16103, -0.25676, -1.4343, 101.84375, 462.59875,
		2, 9, 0.15266, 1.04122, -1.3846, 0.203, 56.361, 193.719,
		1, 2, -0.2419, 0.96993, -0.96993, -0.2419, 603.9128, 21.0296,
		0, 1, 0.936, 0.352, -0.352, 0.936, 478.2, 26.05,
		4, 5, -1.28852, 0.70293, -0.63123, -0.95565, 292.369, 148.662,
		3, 4, 0.16648, 0.89754, -1.43257, 0.26545, 515.285, 65.42375,
		2, 8, 1.04017, -0.15897, 0.2114, 1.3832, 246.714, 112.537,
		3, 6, -0.90804, 0.09462, -0.15077, -1.44932, 85.14, 479.60875,
		2, 9, 0.0758, 1.04964, -1.3958, 0.1008, 59.52, 208.109,
		1, 2, -0.61348, 0.78945, -0.78945, -0.61348, 622.85795, 67.06595,
		0, 1, 0.959, 0.284, -0.284, 0.959, 475.8, 31.6,
		4, 5, -1.28623, 0.70853, -0.63544, -0.9535, 293.5945, 158.8015,
		3, 4, 0.19283, 0.89305, -1.42541, 0.30752, 514.28, 68.525,
		2, 8, 1.03596, -0.1895, 0.252, 1.3776, 246.974, 123.524,
		3, 6, -0.91273, 0.03354, -0.05328, -1.45677, 68.66875, 495,
		2, 9, 0.00526, 1.0528, -1.4, 0.007, 61.305, 222.28,
		1, 2, -0.84473, 0.53526, -0.53526, -0.84473, 622.68345, 109.46845,
		0, 1, 0.975, 0.223, -0.223, 0.975, 472.15, 38,
		4, 5, -1.2827, 0.71247, -0.63827, -0.9505, 293.633, 154.003,
		3, 4, 0.21551, 0.88776, -1.41697, 0.34372, 512.06125, 57.78125,
		2, 8, 1.03069, -0.21582, 0.287, 1.3706, 246.269, 119.569,
		3, 6, -0.91264, -0.02129, 0.03423, -1.45662, 53.64375, 493.7725,
		2, 9, -0.0579, 1.05069, -1.3972, -0.077, 62.657, 221.238,
		1, 2, -0.99676, 0.07976, -0.07976, -0.99676, 600.1345, 148.3525,
		0, 1, 0.986, 0.168, -0.168, 0.986, 468.25, 30.05,
		4, 5, -1.28062, 0.71662, -0.64136, -0.94861, 296.846, 164.317,
		3, 4, 0.23545, 0.88256, -1.40868, 0.37554, 513.1925, 62.87875,
		2, 8, 1.02543, -0.23899, 0.3178, 1.3636, 248.896, 130.637,
		3, 6, -0.91052, -0.06978, 0.11163, -1.45323, 44.165, 506.3675,
		2, 9, -0.1137, 1.04648, -1.3916, -0.1512, 67.658, 234.606,
		1, 2, -0.9403, -0.33931, 0.33931, -0.9403, 566.12735, 184.6067,
		0, 1, 0.993, 0.12, -0.12, 0.993, 468.05, 37.85,
		4, 5, -1.27875, 0.71932, -0.64333, -0.94697, 309.9965, 163.9055,
		3, 4, 0.25176, 0.87838, -1.40202, 0.40159, 524.6375, 57.98125,
		2, 8, 1.02122, -0.25794, 0.343, 1.358, 261.54, 130.625,
		3, 6, -0.90641, -0.11286, 0.18039, -1.44665, 46.91875, 506.735,
		2, 9, -0.16318, 1.04017, -1.3832, -0.217, 83.267, 236.328,
		1, 2, -0.57418, -0.81901, 0.81901, -0.57418, 512.1539, 192.3223,
		0, 1, 0.997, 0.079, -0.079, 0.997, 478.45, 35.25,
		4, 5, -1.27833, 0.72223, -0.64556, -0.94646, 315.5215, 171.4565,
		3, 4, 0.26534, 0.8743, -1.3955, 0.42326, 528.2825, 61.925,
		2, 8, 1.017, -0.27373, 0.364, 1.3524, 266.366, 138.636,
		3, 6, -0.90115, -0.14867, 0.23753, -1.43824, 44.3825, 514.08875,
		2, 9, -0.20424, 1.0328, -1.3734, -0.2716, 91.41, 245.357,
		1, 2, 0.13573, -0.99086, 0.99086, 0.13573, 444.90085, 157.64905,
		0, 1, 0.999, 0.046, -0.046, 0.999, 481.45, 41.15,
		4, 5, -1.27646, 0.72492, -0.64754, -0.94483, 319.672, 171.995,
		3, 4, 0.2753, 0.87124, -1.39062, 0.43915, 531.29125, 59.97375,
		2, 8, 1.01385, -0.28531, 0.3794, 1.3482, 270.259, 139.667,
		3, 6, -0.89571, -0.17899, 0.28593, -1.42956, 43.22875, 513.4925,
		2, 9, -0.23899, 1.02543, -1.3636, -0.3178, 99.299, 246.472,
		1, 2, 0.88421, -0.46765, 0.46765, 0.88421, 425.693, 56.33305,
		0, 1, 1, 0.021, -0.021, 1, 484, 40.55,
		4, 5, -1.27625, 0.72638, -0.64865, -0.94457, 322.1345, 166.7205,
		3, 4, 0.28251, 0.86827, -1.38589, 0.45066, 532.5, 52.81375,
		2, 8, 1.01069, -0.29373, 0.3906, 1.344, 272.334, 134.671,
		3, 6, -0.89011, -0.20385, 0.3256, -1.4206, 42.4575, 505.79625,
		2, 9, -0.26741, 1.01806, -1.3538, -0.3556, 105.934, 240.523,
		1, 2, 1, 0.003, -0.003, 1, 453.299, 1.354,
		0, 1, 1, 0.003, -0.003, 1, 485.2, 34.45
	];

	//---------------- Colors ----------------

	//'#RRGGBB' -> 0xRRGGBB  (-1 if invalid)
	public static function hexToRGB(hex:String):Int
	{
		if(hex == null) return -1;
		hex = hex.trim().replace('#', '').toUpperCase();
		if(hex.length != 6) return -1;
		var value:Int = 0;
		for (i in 0...6)
		{
			var d:Int = '0123456789ABCDEF'.indexOf(hex.charAt(i));
			if(d < 0) return -1;
			value = value * 16 + d;
		}
		return value;
	}

	//Color of every part (index = part id), -1 = original color
	public static function colorTable():Array<Int>
	{
		var table:Array<Int> = [];
		for (i in 0...PART_NAMES.length)
		{
			var rgb:Int = -1;
			if(i > 0 && ClientPrefs.sawColors != null && ClientPrefs.sawColors.exists(PART_NAMES[i]))
				rgb = hexToRGB(ClientPrefs.sawColors.get(PART_NAMES[i]));
			table.push(rgb);
		}
		return table;
	}

	static function recolorPixel(p:Int, id:Int, table:Array<Int>):Int
	{
		if(id <= 0 || id >= table.length) return p;
		var col:Int = table[id];
		if(col < 0) return p;

		var a:Int = (p >> 24) & 0xFF;
		var r:Int = (p >> 16) & 0xFF;
		var g:Int = (p >> 8) & 0xFF;
		var b:Int = p & 0xFF;
		var cr:Int = (col >> 16) & 0xFF;
		var cg:Int = (col >> 8) & 0xFF;
		var cb:Int = col & 0xFF;
		var ref:Float = PART_REF[id];
		var f:Float = (r * 0.299 + g * 0.587 + b * 0.114) / ref;
		if(f <= 1)
		{
			r = Std.int(cr * f);
			g = Std.int(cg * f);
			b = Std.int(cb * f);
		}
		else
		{
			//Highlights: from the chosen color towards white
			var t:Float = (f - 1) / (255 / ref - 1);
			if(t > 1) t = 1;
			r = Std.int(cr + (255 - cr) * t);
			g = Std.int(cg + (255 - cg) * t);
			b = Std.int(cb + (255 - cb) * t);
		}
		return (a << 24) | (r << 16) | (g << 8) | b;
	}

	//---------------- Chain (taken from attackv6.png, drawn behind the arm) ----------------

	static inline var CHAIN_PART:Int = 12;
	static inline var SINGLE_HEIGHT:Int = 26;	//Rows of the tile that belong to the upper chain
	static inline var SINGLE_Y:Int = 8;
	static inline var LOWER_FROM:Int = 19;	//First row of the lower chain
	static inline var LOWER_Y:Int = 11;
	static inline var CHAIN_PITCH:Int = 69;	//Length of one link + its joint
	static inline var CHAIN_TILE:String = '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';

	//Curve of the chain in every frame: end behind the arm (x, y), control point (x, y), end at the saw (x, y)
	static var CHAIN:Array<Float> = [
		1995.4, 535.5, 2234.3, 420, 2505, 134.2,
		2099.3, 490, 2421.9, 329.4, 2873.9, 125.3,
		2061, 295.9, 2571.7, 216.7, 3184.7, 116.3,
		2087, 206.3, 2629, 210.9, 3261.3, 114.8,
		2059.1, 206.5, 2617.2, 218.2, 3268.1, 115.7,
		2060.2, 203.3, 2623.9, 219.9, 3272.7, 116.2,
		2092.6, 180.1, 2634.8, 203.6, 3271.5, 115.8,
		1738.2, 217.6, 2292.9, 225.3, 2937, 128.3,
		1447.9, 246.4, 1991.1, 237.1, 2621.6, 140,
		1177.9, 272.6, 1698.3, 253.5, 2325.3, 151,
		924.6, 296.7, 1440.8, 270.5, 2047.9, 161.2,
		697.2, 318, 1202.9, 281, 1789.7, 170.7,
		488.9, 337, 951.8, 287.7, 1550.4, 179.4,
		314.3, 349, 763.8, 297.4, 1330.6, 187.4,
		157, 356.6, 598.9, 308, 1129.7, 194.9,
		17.3, 355.7, 444.8, 311.5, 964.1, 198.5,
		-114.9, 355.7, 312.6, 311.5, 832, 198.5,
		-231.5, 355.7, 196, 311.5, 715.3, 198.5,
		-332.7, 355.7, 94.8, 311.5, 614.1, 198.5,
		-418.3, 355.7, 9.2, 311.5, 528.6, 198.5,
		-488.3, 355.7, -60.8, 311.5, 458.6, 198.5,
		-542.7, 355.7, -115.2, 311.5, 404.1, 198.5,
		-581.5, 355.7, -154, 311.5, 365.3, 198.5,
		-604.9, 355.7, -177.4, 311.5, 342, 198.5,
		-612.7, 355.7, -185.2, 311.5, 334.1, 198.5,
		121.7, 678.6, 341.8, 751.7, 491.4, 424,
		155.7, 666.9, 366.5, 666.1, 537.6, 376.2,
		182.6, 651, 440, 592.9, 581.2, 333.2,
		203.9, 624.7, 442.6, 497.3, 619, 292.1,
		222.9, 590.6, 492.8, 499.4, 655.6, 257.2,
		241.1, 579.2, 521, 471.7, 687.6, 225.4,
		257.2, 561.8, 509.7, 464.1, 715.4, 196.9,
		272.9, 529.1, 543, 396.6, 739.1, 172,
		288.2, 494, 554.2, 362.7, 759.1, 151.1,
		294.8, 509.2, 572.2, 385.6, 776.5, 135.3,
		308.6, 476.9, 580.8, 340.7, 788.6, 121.8,
		307.1, 496.4, 543.1, 431.6, 798.5, 113.8
	];

	static function makeChainTile(table:Array<Int>):BitmapData
	{
		var tile:BitmapData = BitmapData.fromBytes(haxe.crypto.Base64.decode(CHAIN_TILE));
		var chains:Int = chainCount();
		if(chains == 1 || chains == 3) //Keeps one of the two (the middle bar closes its links), centered on the same path
		{
			var single:BitmapData = new BitmapData(tile.width, tile.height, true, 0);
			single.copyPixels(tile, new Rectangle(0, chains == 1 ? 0 : LOWER_FROM, tile.width, SINGLE_HEIGHT), new Point(0, chains == 1 ? SINGLE_Y : LOWER_Y));
			tile.dispose();
			tile = single;
		}
		var col:Int = CHAIN_PART < table.length ? table[CHAIN_PART] : -1;
		if(col >= 0) //The original is pure black, so the chosen color replaces it and the alpha is kept
			tile.colorTransform(tile.rect, new openfl.geom.ColorTransform(0, 0, 0, 1, (col >> 16) & 0xFF, (col >> 8) & 0xFF, col & 0xFF, 0));
		return tile;
	}

	public static inline var CHAINS_KEY:String = 'Chains';	//Stored next to the colors in ClientPrefs.sawColors

	//The chain of attackv6 is two joined chains: 0 = none, 1 = only the upper one, 2 = both, 3 = only the lower one
	public static function chainCount():Int
	{
		if(ClientPrefs.sawColors == null || !ClientPrefs.sawColors.exists(CHAINS_KEY)) return 2;
		var n:Null<Int> = Std.parseInt(ClientPrefs.sawColors.get(CHAINS_KEY));
		return (n == null || n < 0 || n > 3) ? 2 : n;
	}

	public static inline var ALPHA_KEY:String = 'ChainAlpha';	//Chain opacity in percent

	public static function chainAlpha():Int
	{
		if(ClientPrefs.sawColors == null || !ClientPrefs.sawColors.exists(ALPHA_KEY)) return 100;
		var n:Null<Int> = Std.parseInt(ClientPrefs.sawColors.get(ALPHA_KEY));
		return (n == null || n < 10 || n > 100) ? 100 : n;
	}

	//Frame a blended with frame b by k
	static function drawChains(target:BitmapData, a:Int, b:Int, k:Float, dx:Float, dy:Float, tile:BitmapData, clip:Rectangle):Void
	{
		if(tile == null || chainCount() < 1) return;

		var q:Array<Float> = [for (j in 0...6) lerp(CHAIN[a * 6 + j], CHAIN[b * 6 + j], k)];
		var xs:Array<Float> = [], ys:Array<Float> = [];
		for (i in 0...101)
		{
			var s:Float = i / 100;
			var r:Float = 1 - s;
			xs.push(r * r * q[0] + 2 * r * s * q[2] + s * s * q[4]);
			ys.push(r * r * q[1] + 2 * r * s * q[3] + s * s * q[5]);
		}
		drawLinks(target, xs, ys, dx, dy, tile, clip);

		//Only the chain is on the frame at this point, so fading the whole area keeps the joints even
		var alpha:Int = chainAlpha();
		if(alpha < 100)
			target.colorTransform(clip != null ? clip : target.rect, new openfl.geom.ColorTransform(1, 1, 1, alpha / 100));
	}

	//Point of the path at distance v
	static function along(p:Array<Float>, len:Array<Float>, v:Float):Float
	{
		var i:Int = 1;
		while(i < len.length - 1 && len[i] < v) i++;
		var seg:Float = len[i] - len[i - 1];
		return seg <= 0 ? p[i] : p[i - 1] + (p[i] - p[i - 1]) * (v - len[i - 1]) / seg;
	}

	//A whole number of links (stretched very slightly), so none is cut or sticks out
	static function drawLinks(target:BitmapData, xs:Array<Float>, ys:Array<Float>, dx:Float, dy:Float, tile:BitmapData, clip:Rectangle):Void
	{
		var len:Array<Float> = [0];
		for (i in 1...xs.length)
			len.push(len[i - 1] + Math.sqrt(Math.pow(xs[i] - xs[i - 1], 2) + Math.pow(ys[i] - ys[i - 1], 2)));
		var total:Float = len[len.length - 1];
		var count:Int = Std.int(Math.max(1, Math.round(total / CHAIN_PITCH)));
		var step:Float = total / count;
		for (n in 0...count)
		{
			var u:Float = total - step * (n + 0.5);
			var from:Float = Math.max(u - 12, 0);
			var to:Float = Math.min(u + 12, total);
			var tx:Float = along(xs, len, to) - along(xs, len, from);
			var ty:Float = along(ys, len, to) - along(ys, len, from);
			var d:Float = Math.sqrt(tx * tx + ty * ty);
			tx /= d;
			ty /= d;
			var m:Matrix = new Matrix();
			m.translate(-tile.width / 2, -tile.height / 2);
			m.scale(step / CHAIN_PITCH, 1);
			m.concat(new Matrix(tx, ty, -ty, tx, along(xs, len, u) + dx, along(ys, len, u) + dy));
			target.draw(tile, m, null, null, clip, true);
		}
	}

	//---------------- Building ----------------

	public static function frameCount():Int
	{
		return Std.int(FRAMES.length / 10);
	}

	public static function frameName(i:Int):String
	{
		if(i < FIRE_COUNT) return 'kb_attack_animation_fire' + StringTools.lpad(Std.string(i), '0', 4);
		return 'kb_attack_animation_prepare' + StringTools.lpad(Std.string(i - FIRE_COUNT), '0', 4);
	}

	//x, y, width, height, offset x, offset y of frame i
	public static function frameRect(i:Int):Array<Int>
	{
		var f:Int = i * 10;
		return [FRAMES[f + 2], FRAMES[f + 3], FRAMES[f + 4], FRAMES[f + 5], FRAMES[f + 6], FRAMES[f + 7]];
	}

	static var embeddedBitmap:BitmapData = null;

	public static function loadSpritemap():BitmapData
	{
		//1) Embedded in the executable
		try
		{
			if(embeddedBitmap == null && openfl.utils.Assets.exists(EMBEDDED_IMAGE, openfl.utils.AssetType.IMAGE))
				embeddedBitmap = openfl.utils.Assets.getBitmapData(EMBEDDED_IMAGE, false);
			if(embeddedBitmap != null) return embeddedBitmap;
		}
		catch(e:Dynamic)
		{
			trace('SawAtlas: could not load embedded ' + EMBEDDED_IMAGE + ': ' + e);
		}

		//2) Normal images folder
		try
		{
			var raw:Dynamic = Paths.image(SPRITEMAP_IMAGE);
			if(raw == null) return null;
			if(Std.isOfType(raw, FlxGraphic))
			{
				var graphic:FlxGraphic = cast raw;
				return graphic.bitmap;
			}
			if(Std.isOfType(raw, BitmapData)) return cast raw;
		}
		catch(e:Dynamic)
		{
			trace('SawAtlas: could not load ' + SPRITEMAP_IMAGE + ': ' + e);
		}
		return null;
	}

	//Copies every piece out of the spritemap and recolors it. Key = sprite + '_' + part id
	public static function makePieces(src:BitmapData, table:Array<Int>):Map<String, BitmapData>
	{
		var pieces:Map<String, BitmapData> = new Map<String, BitmapData>();
		if(src == null) return pieces;
		pieces.set('chain', makeChainTile(table));

		var i:Int = 0;
		while(i < OPS.length)
		{
			var spr:Int = Std.int(OPS[i]);
			var part:Int = Std.int(OPS[i + 1]);
			i += 8;
			var key:String = spr + '_' + part;
			if(pieces.exists(key)) continue;

			var rx:Int = SPRITE_RECTS[spr * 4];
			var ry:Int = SPRITE_RECTS[spr * 4 + 1];
			var rw:Int = SPRITE_RECTS[spr * 4 + 2];
			var rh:Int = SPRITE_RECTS[spr * 4 + 3];
			var rect:Rectangle = new Rectangle(rx, ry, rw, rh);
			var pix:openfl.Vector<UInt> = src.getVector(rect);

			for (n in 0...pix.length)
			{
				var p:Int = pix[n];
				if(((p >> 24) & 0xFF) == 0) continue;
				var id:Int = part;
				if(spr == DISK_SPRITE)
				{
					var px:Float = (n % rw) + 0.5 - MINI_X;
					var py:Float = Std.int(n / rw) + 0.5 - MINI_Y;
					if((px * px) / (MINI_RX * MINI_RX) + (py * py) / (MINI_RY * MINI_RY) < 1) id = 11;
				}
				pix[n] = recolorPixel(p, id, table);
			}

			var bmp:BitmapData = new BitmapData(rw, rh, true, 0);
			bmp.setVector(new Rectangle(0, 0, rw, rh), pix);
			pieces.set(key, bmp);
		}
		return pieces;
	}

	//Draws frame i into target, with the frame's top-left corner at (x, y)
	public static function drawFrame(i:Int, target:BitmapData, x:Int, y:Int, pieces:Map<String, BitmapData>):Void
	{
		var f:Int = i * 10;
		var first:Int = FRAMES[f];
		var count:Int = FRAMES[f + 1];
		var clip:Rectangle = new Rectangle(x, y, FRAMES[f + 4], FRAMES[f + 5]);

		//The chain goes first: the whole saw is drawn over it, in its original order
		drawChains(target, i, i, 0, x - FRAMES[f + 6], y - FRAMES[f + 7], pieces.get('chain'), clip);

		for (k in 0...count)
			{
			var o:Int = (first + k) * 8;
			var piece:BitmapData = pieces.get(Std.int(OPS[o]) + '_' + Std.int(OPS[o + 1]));
			if(piece == null) continue;
			var m:Matrix = new Matrix(OPS[o + 2], OPS[o + 3], OPS[o + 4], OPS[o + 5], OPS[o + 6] + x, OPS[o + 7] + y);
			target.draw(piece, m, null, null, clip, true);
		}
	}

	//Builds every Prepare / Fire frame with the saved colors (same frame names and sizes as attackv6.xml)
	//Returns null if spritemap1.png is missing
	public static function buildFrames(?table:Array<Int>):FlxAtlasFrames
	{
		try
		{
			var src:BitmapData = loadSpritemap();
			if(src == null) return null;
			if(table == null) table = colorTable();

			var pieces:Map<String, BitmapData> = makePieces(src, table);
			var sheet:BitmapData = new BitmapData(SHEET_W, SHEET_H, true, 0);
			var count:Int = frameCount();
			for (i in 0...count)
				drawFrame(i, sheet, FRAMES[i * 10 + 2], FRAMES[i * 10 + 3], pieces);
			for (bmp in pieces) bmp.dispose();

			var graphic:FlxGraphic = FlxGraphic.fromBitmapData(sheet, false, null, false);
			var frames:FlxAtlasFrames = new FlxAtlasFrames(graphic);
			for (i in 0...count)
			{
				var f:Int = i * 10;
				frames.addAtlasFrame(FlxRect.get(FRAMES[f + 2], FRAMES[f + 3], FRAMES[f + 4], FRAMES[f + 5]),
					FlxPoint.get(FRAMES[f + 8], FRAMES[f + 9]),
					FlxPoint.get(FRAMES[f + 6], FRAMES[f + 7]),
					frameName(i));
			}
			return frames;
		}
		catch(e:Dynamic)
		{
			trace('SawAtlas error: ' + e);
		}
		return null;
	}

	//---------------- Export (Options > Saw Colors, CTRL+S) ----------------
	//Builds ONLY attackv6.png (CTRL+S asks where to save it). Every game uses the same universal attackv6.xml, so every frame is put exactly where that xml says
	//(x, y, width, height and frameX / frameY / frameWidth / frameHeight of its 20 fire + 12 prepare frames).

	public static inline var EXPORT_NAME:String = 'attackv6';
	public static inline var UNI_FIRE:Int = 20;
	public static inline var UNI_PREPARE:Int = 12;
	public static inline var UNI_COUNT:Int = 32;
	public static inline var UNI_SHEET_W:Int = 4096;
	public static inline var UNI_SHEET_H:Int = 4096;

	//The universal attackv6.xml: x, y, width, height, frameX, frameY, frameWidth, frameHeight of every frame
	//(kb_attack_animation_fire0000-0019, then kb_attack_animation_prepare0000-0011). frameX / frameY are negative offsets.
	public static var UNI:Array<Int> = [
		2, 2, 652, 659, -1954, -12, 3387, 671,
		656, 2, 1040, 641, -1942, -6, 3387, 671,
		1698, 2, 1332, 337, -1966, -1, 3387, 671,
		2, 663, 1393, 239, -1983, 0, 3387, 671,
		1397, 663, 1396, 231, -1987, -1, 3387, 671,
		2, 904, 1396, 225, -1991, -2, 3387, 671,
		1400, 904, 1398, 222, -1989, -2, 3387, 671,
		2, 1131, 1364, 239, -1723, -12, 3387, 671,
		1368, 1131, 1333, 255, -1476, -22, 3387, 671,
		2703, 1131, 1306, 269, -1247, -30, 3387, 671,
		2, 1402, 1279, 282, -1038, -38, 3387, 671,
		1283, 1402, 1256, 293, -847, -45, 3387, 671,
		2541, 1402, 1235, 303, -675, -52, 3387, 671,
		2, 1707, 1216, 312, -522, -57, 3387, 671,
		1220, 1707, 1199, 319, -388, -62, 3387, 671,
		2421, 1707, 1184, 325, -273, -67, 3387, 671,
		2, 2034, 1172, 331, -177, -70, 3387, 671,
		1176, 2034, 1162, 335, -99, -73, 3387, 671,
		2340, 2034, 1155, 339, -40, -75, 3387, 671,
		2, 2375, 1150, 340, 0, -77, 3387, 671,
		1154, 2375, 618, 451, 0, -297, 914, 748,
		1774, 2375, 616, 469, -44, -250, 914, 748,
		2392, 2375, 595, 467, -87, -224, 914, 748,
		2989, 2375, 603, 487, -126, -177, 914, 748,
		2, 2864, 619, 511, -163, -128, 914, 748,
		623, 2864, 617, 515, -197, -100, 914, 748,
		1242, 2864, 596, 496, -224, -98, 914, 748,
		1840, 2864, 617, 520, -242, -57, 914, 748,
		2459, 2864, 632, 537, -253, -24, 914, 748,
		3093, 2864, 616, 521, -262, -26, 914, 748,
		2, 3403, 644, 536, -270, 0, 914, 748,
		648, 3403, 620, 505, -277, -21, 914, 748
	];

	//Animation moment drawn in every frame of the universal xml. The universal fire animation has 20 frames and the saw animation
	//has 25, so some moments fall between two frames and are blended. Prepare uses its 12 frames as they are (25-36)
	static var UNI_T:Array<Float> = [
		0, 1, 2, 3, 4, 5, 6, 6.85, 7.73, 8.58, 9.4, 10.19, 10.94, 11.65, 12.3, 12.89, 13.42, 13.86, 14.22, 14.48, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36
	];

	static inline function lerp(a:Float, b:Float, k:Float):Float
	{
		return a + (b - a) * k;
	}

	//Draws the animation at moment t (frame index, may have decimals) into target. (originX, originY) = the point of the
	//original frame that goes to the top-left corner of target
	public static function drawFrameAt(t:Float, target:BitmapData, originX:Float, originY:Float, pieces:Map<String, BitmapData>):Void
	{
		var a:Int = Std.int(t);
		var b:Int = a + 1;
		var k:Float = t - a;
		if(b >= frameCount() || k < 0.0001)
		{
			b = a;
			k = 0;
		}
		var fa:Int = a * 10;
		var fb:Int = b * 10;
		drawChains(target, a, b, k, -originX, -originY, pieces.get('chain'), null);

		for (n in 0...FRAMES[fa + 1])
			{
			var oa:Int = (FRAMES[fa] + n) * 8;
			var ob:Int = (FRAMES[fb] + n) * 8;
			var piece:BitmapData = pieces.get(Std.int(OPS[oa]) + '_' + Std.int(OPS[oa + 1]));
			if(piece == null) continue;
			var m:Matrix = new Matrix(lerp(OPS[oa + 2], OPS[ob + 2], k), lerp(OPS[oa + 3], OPS[ob + 3], k),
				lerp(OPS[oa + 4], OPS[ob + 4], k), lerp(OPS[oa + 5], OPS[ob + 5], k),
				lerp(FRAMES[fa + 6] + OPS[oa + 6], FRAMES[fb + 6] + OPS[ob + 6], k) - originX,
				lerp(FRAMES[fa + 7] + OPS[oa + 7], FRAMES[fb + 7] + OPS[ob + 7], k) - originY);
			target.draw(piece, m, null, null, null, true);
		}
	}

	//Builds the 4096x4096 sheet with the saved colors (every frame in the place the universal xml says).
	//Returns the sheet (the caller disposes it) or null if the spritemap is missing
	public static function exportSheet(?table:Array<Int>):BitmapData
	{
		try
		{
			var src:BitmapData = loadSpritemap();
			if(src == null) return null;
			if(table == null) table = colorTable();

			var pieces:Map<String, BitmapData> = makePieces(src, table);
			var sheet:BitmapData = new BitmapData(UNI_SHEET_W, UNI_SHEET_H, true, 0);
			for (i in 0...UNI_COUNT)
			{
				var u:Int = i * 8;
				var cell:BitmapData = new BitmapData(UNI[u + 2], UNI[u + 3], true, 0);
				drawFrameAt(UNI_T[i], cell, -UNI[u + 4], -UNI[u + 5], pieces);
				sheet.copyPixels(cell, cell.rect, new Point(UNI[u], UNI[u + 1]));
				cell.dispose();
			}
			for (bmp in pieces) bmp.dispose();
			return sheet;
		}
		catch(e:Dynamic)
		{
			trace('SawAtlas export error: ' + e);
		}
		return null;
	}

	public static function encodePng(sheet:BitmapData):openfl.utils.ByteArray
	{
		return sheet.encode(sheet.rect, new openfl.display.PNGEncoderOptions());
	}
}

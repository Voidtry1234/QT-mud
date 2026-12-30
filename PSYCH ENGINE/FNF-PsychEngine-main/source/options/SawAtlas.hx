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

class SawAtlas
{
	public static inline var EMBEDDED_IMAGE:String = 'embed/spritemap1.png';
	public static inline var SPRITEMAP_IMAGE:String = 'hazard/qt-port/saw/spritemap1';
	public static inline var FIRE_COUNT:Int = 25;
	public static inline var PREPARE_COUNT:Int = 12;
	public static inline var SHEET_W:Int = 4096;
	public static inline var SHEET_H:Int = 3853;

	public static var PART_NAMES:Array<String> = ['', 'Disk', 'Blades', 'Spinning Blades', 'Stick 1', 'Stick 2', 'Stick 3', 'Stick 4', 'Ball 1', 'Ball 2', 'Ball 3', 'Mini Disk', 'Chain'];
	static var PART_REF:Array<Float> = [128, 172, 222, 157, 128, 128, 128, 128, 170, 170, 170, 100, 1];
	public static var PREPARE_PARTS:Array<Int> = [1, 11, 2, 4, 5, 6, 8, 9, 12];
	public static var FIRE_PARTS:Array<Int> = [1, 11, 3, 4, 5, 6, 7, 8, 9, 10, 12];

	static inline var DISK_SPRITE:Int = 0;
	static inline var SPIN_SPRITE:Int = 5;
	static inline var SPIN_X:Float = 88;
	static inline var SPIN_Y:Float = 98.2;
	static inline var MINI_X:Float = 48.5;
	static inline var MINI_Y:Float = 42;
	static inline var MINI_RX:Float = 18;
	static inline var MINI_RY:Float = 17;

	static var SPRITE_RECTS:Array<Int> = [
		329, 9, 97, 92,
		9, 210, 168, 152,
		269, 201, 57, 43,
		269, 9, 52, 184,
		185, 280, 182, 58,
		9, 9, 188, 193,
		205, 9, 56, 263
	];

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

	static var OPS:Array<Float> = [
		4, 5, -1.33177, 0.60908, -0.55567, -1.00052, 577.31443, 107.86979,
		3, 4, -0.29261, -0.86922, 1.56922, -0.65582, 68.82698, 308.03552,
		2, 8, 1.01069, -0.29373, 0.3906, 1.344, 290.234, 150.371,
		3, 6, -0.88017, -0.27097, 0.42289, -2.24992, 38.04797, 671.92083,
		2, 9, -0.26741, 1.01806, -1.3538, -0.3556, 120.984, 259.523,
		6, 7, 0.83236, 0.19501, -0.28222, 1.51137, 69.52567, 254.15359,
		2, 10, -0.26741, 1.01806, -1.3538, -0.3556, 120.984, 259.523,
		5, 3, 1, 0.003, -0.003, 1, 463.006, -0.076,
		0, 1, 1, 0.003, -0.003, 1, 504.85, 52.05,
		4, 5, -1.4427, 0.45914, -0.44255, -1.05667, 957.09256, 111.1777,
		3, 4, -0.12746, -0.90786, 1.559, -0.31962, 431.20152, 227.36073,
		2, 8, 1.04017, -0.16213, 0.2156, 1.3832, 658.632, 121.214,
		3, 6, -0.56027, -0.72401, 0.9024, -0.73711, 312.70983, 350.75103,
		2, 9, -0.92962, 0.75696, -0.8848, -1.085, 495.455, 205.779,
		6, 7, 0.55446, 0.65261, -1.26705, 1.20724, 319.51772, 292.8852,
		2, 10, -0.91909, 0.77065, -0.9002, -1.0724, 358.949, 326.616,
		5, 3, 1, 0.003, -0.003, 1, 843.406, 0.624,
		0, 1, 1, 0.003, -0.003, 1, 885.25, 52.75,
		4, 5, -1.53603, 0.28118, -0.31623, -1.10217, 1255.95547, 113.62413,
		3, 4, 0.01887, -0.91656, 1.556, -0.0614, 715.52451, 153.88161,
		2, 8, 1.05175, -0.04948, 0.0658, 1.3986, 949.62433, 87.90375,
		3, 6, -0.08055, -0.91505, 1.77759, -0.29855, 436.96949, 211.56006,
		2, 9, -1.30652, 0.20424, -0.2156, -1.3832, 779.145, 157.826,
		6, 7, 0.16865, 0.83968, -1.86099, 0.50395, 483.32861, 161.86112,
		2, 10, -1.29389, 0.27162, -0.287, -1.3692, 502.731, 210.06,
		5, 3, 1, 0.003, -0.003, 1, 1143.306, 0.324,
		0, 1, 1, 0.003, -0.003, 1, 1185.15, 52.45,
		4, 5, -1.55577, 0.23984, -0.28803, -1.11073, 1320.41154, 113.82899,
		3, 4, 0.04504, -0.91591, 1.57942, -0.01994, 773.01232, 139.60613,
		2, 8, 1.0528, -0.02421, 0.0322, 1.4, 1012.55859, 79.9561,
		3, 6, 0.02256, -0.91914, 1.9534, -0.12769, 462.36789, 168.89588,
		2, 9, -1.3339, 0.05159, -0.0546, -1.3986, 834.819, 148.815,
		6, 7, 0.05404, 0.85569, -1.97772, 0.26386, 517.61716, 124.63731,
		2, 10, -1.36443, 0.10528, -0.1078, -1.3958, 530.852, 174.968,
		5, 3, 1, 0.003, -0.003, 1, 1208.006, -0.076,
		0, 1, 1, 0.003, -0.003, 1, 1249.85, 52.05,
		4, 5, -1.55769, 0.23636, -0.28571, -1.11137, 1323.14487, 113.72861,
		3, 4, 0.04667, -0.91578, 1.57117, -0.01601, 776.86915, 138.21258,
		2, 8, 1.0528, -0.02421, 0.0322, 1.4, 1015.0593, 79.23596,
		3, 6, 0.01305, -0.91924, 1.92492, -0.14204, 471.27306, 170.00467,
		2, 9, -1.31705, 0.05475, -0.0588, -1.3986, 838.207, 147.388,
		6, 7, 0.0356, 0.85656, -2.01041, 0.22718, 526.83421, 126.06884,
		2, 10, -1.38548, 0.08001, -0.0812, -1.3972, 539.196, 176.628,
		5, 3, 1, 0.003, -0.003, 1, 1210.756, -0.226,
		0, 1, 1, 0.003, -0.003, 1, 1252.6, 51.9,
		4, 5, -1.55915, 0.2342, -0.28431, -1.11177, 1324.7882, 114.30938,
		3, 4, 0.04768, -0.9157, 1.56577, -0.01357, 779.21019, 137.99043,
		2, 8, 1.0528, -0.02421, 0.0322, 1.4, 1016.50974, 79.43199,
		3, 6, 0.00646, -0.91922, 1.90455, -0.15158, 477.2226, 171.44193,
		2, 9, -1.30652, 0.0579, -0.0616, -1.3986, 840.255, 147.111,
		6, 7, 0.023, 0.85728, -2.03187, 0.20124, 532.96931, 127.74224,
		2, 10, -1.39917, 0.06212, -0.0616, -1.3986, 544.697, 178.475,
		5, 3, 1, 0.003, -0.003, 1, 1212.406, 0.324,
		0, 1, 1, 0.003, -0.003, 1, 1254.25, 52.45,
		4, 5, -1.58288, 0.21073, -0.27031, -1.11593, 1334.92333, 114.54124,
		3, 4, 0.06402, -0.91492, 1.60807, 0.00944, 778.1887, 130.10834,
		2, 8, 1.0528, -0.02421, 0.0322, 1.4, 1023.16872, 75.48988,
		3, 6, 0.03278, -0.91861, 1.90154, -0.09572, 476.86447, 154.36267,
		2, 9, -1.30652, 0.0579, -0.0616, -1.3986, 840.155, 139.561,
		6, 7, 0.023, 0.85728, -2.03187, 0.20124, 533.11931, 111.44224,
		2, 10, -1.39917, 0.06212, -0.0616, -1.3986, 544.847, 162.175,
		5, 3, 1, 0.003, -0.003, 1, 1222.506, 0.224,
		0, 1, 1, 0.003, -0.003, 1, 1264.35, 52.35,
		4, 5, -1.58086, 0.2272, -0.28195, -1.11312, 1297.30913, 114.52655,
		3, 4, 0.05298, -0.91482, 1.57947, -0.00632, 745.63598, 135.69978,
		2, 8, 1.04543, -0.0358, 0.0476, 1.3986, 985.30294, 78.76075,
		3, 6, 0.01541, -0.9185, 1.83545, -0.11861, 455.45102, 163.63486,
		2, 9, -1.2602, 0.08001, -0.0868, -1.3972, 806.201, 144.278,
		6, 7, 0.04898, 0.85513, -1.94217, 0.24395, 508.5223, 119.82069,
		2, 10, -1.33916, 0.09159, -0.0938, -1.3958, 521.146, 170.235,
		5, 3, 0.993, -0.008, 0.008, 1, 1184.278, 1.436,
		0, 1, 0.993, -0.008, 0.008, 1, 1226.4, 53.1,
		4, 5, -1.57808, 0.24419, -0.29386, -1.11025, 1261.78949, 113.70516,
		3, 4, 0.04176, -0.91558, 1.55388, -0.02211, 714.78978, 140.60351,
		2, 8, 1.03806, -0.04632, 0.0616, 1.3986, 949.67978, 81.25508,
		3, 6, -0.00145, -0.91738, 1.77229, -0.13942, 435.26688, 171.81619,
		2, 9, -1.21598, 0.10002, -0.1106, -1.3944, 774.021, 148.319,
		6, 7, 0.07334, 0.85349, -1.85576, 0.27913, 485.29081, 127.25797,
		2, 10, -1.28126, 0.11581, -0.1232, -1.3944, 498.725, 177.434,
		5, 3, 0.987, -0.019, 0.019, 1, 1148.058, 1.848,
		0, 1, 0.987, -0.019, 0.019, 1, 1190.5, 53.05,
		4, 5, -1.57639, 0.26031, -0.30534, -1.10627, 1228.47885, 114.1737,
		3, 4, 0.03103, -0.91634, 1.52958, -0.0367, 685.75285, 146.49193,
		2, 8, 1.03174, -0.0558, 0.0756, 1.3986, 916.0687, 84.90603,
		3, 6, -0.01926, -0.9172, 1.71279, -0.16077, 416.32555, 181.11883,
		2, 9, -1.17492, 0.11686, -0.1344, -1.393, 743.768, 153.481,
		6, 7, 0.09733, 0.85058, -1.77408, 0.31114, 463.41078, 135.86471,
		2, 10, -1.22651, 0.13792, -0.1512, -1.3916, 477.637, 185.757,
		5, 3, 0.981, -0.029, 0.029, 1, 1114.14, 3.468,
		0, 1, 0.981, -0.029, 0.029, 1, 1156.85, 54.25,
		4, 5, -1.57413, 0.27628, -0.31657, -1.10355, 1197.00634, 113.96723,
		3, 4, 0.02065, -0.91593, 1.50725, -0.0507, 658.31152, 151.4917,
		2, 8, 1.02543, -0.06527, 0.0868, 1.3972, 884.46119, 87.83494,
		3, 6, -0.03711, -0.9158, 1.65717, -0.1816, 398.35488, 189.44094,
		2, 9, -1.13597, 0.1316, -0.1554, -1.3902, 715.145, 157.817,
		6, 7, 0.11927, 0.84673, -1.69706, 0.33692, 442.66903, 143.63696,
		2, 10, -1.17492, 0.15581, -0.1778, -1.3874, 457.632, 193.222,
		5, 3, 0.976, -0.038, 0.039, 0.999, 1081.98, 4.398,
		0, 1, 0.976, -0.038, 0.039, 0.999, 1125, 54.75,
		4, 5, -1.57153, 0.29135, -0.32713, -1.10086, 1168.77833, 113.16596,
		3, 4, 0.01086, -0.91565, 1.48649, -0.06355, 633.91675, 155.55051,
		2, 8, 1.02016, -0.0737, 0.0994, 1.3958, 856.1242, 89.98328,
		3, 6, -0.0544, -0.91493, 1.60626, -0.20068, 382.64593, 196.55075,
		2, 9, -1.09912, 0.14423, -0.1736, -1.3888, 689.602, 161.315,
		6, 7, 0.13976, 0.84344, -1.62641, 0.35821, 424.39232, 150.26362,
		2, 10, -1.12755, 0.17055, -0.2016, -1.3846, 440.025, 199.608,
		5, 3, 0.97, -0.046, 0.047, 0.999, 1053.366, 4.534,
		0, 1, 0.97, -0.046, 0.047, 0.999, 1096.55, 54.55,
		4, 5, -1.56911, 0.30566, -0.33719, -1.09718, 1141.73859, 113.66082,
		3, 4, 0.00147, -0.91618, 1.46822, -0.07563, 610.26624, 160.7096,
		2, 8, 1.0149, -0.08107, 0.1106, 1.3958, 828.99675, 93.27968,
		3, 6, -0.0719, -0.91308, 1.55832, -0.21967, 367.22381, 204.71209,
		2, 9, -1.06543, 0.15476, -0.1918, -1.386, 664.936, 165.937,
		6, 7, 0.15827, 0.83934, -1.56043, 0.3748, 406.55263, 158.05109,
		2, 10, -1.08333, 0.18213, -0.224, -1.3804, 422.801, 207.127,
		5, 3, 0.965, -0.054, 0.056, 0.998, 1025.758, 6.072,
		0, 1, 0.965, -0.054, 0.056, 0.998, 1069.2, 55.7,
		4, 5, -1.56752, 0.31918, -0.34673, -1.09471, 1116.00617, 113.42881,
		3, 4, -0.00719, -0.91564, 1.45095, -0.08661, 587.60994, 164.73921,
		2, 8, 1.00964, -0.08844, 0.1204, 1.3944, 803.08515, 95.6964,
		3, 6, -0.08864, -0.91105, 1.51418, -0.23697, 352.15673, 211.48953,
		2, 9, -1.0349, 0.16318, -0.2086, -1.3832, 641.353, 169.527,
		6, 7, 0.17659, 0.83573, -1.49918, 0.38998, 389.21019, 164.49128,
		2, 10, -1.04227, 0.19266, -0.245, -1.3776, 406.06, 213.349,
		5, 3, 0.961, -0.061, 0.063, 0.998, 999.562, 6.666,
		0, 1, 0.961, -0.061, 0.063, 0.998, 1043.2, 56,
		4, 5, -1.56511, 0.33211, -0.35578, -1.09122, 1093.05798, 113.58519,
		3, 4, -0.01565, -0.91588, 1.43481, -0.09705, 567.69919, 169.02773,
		2, 8, 1.00437, -0.09475, 0.1288, 1.3944, 780.14719, 98.3809,
		3, 6, -0.10408, -0.90877, 1.47447, -0.2522, 339.06084, 218.15629,
		2, 9, -1.00542, 0.17161, -0.224, -1.3804, 620.535, 173.367,
		6, 7, 0.19232, 0.83137, -1.44272, 0.40044, 374.05641, 170.94112,
		2, 10, -1.00437, 0.20003, -0.2632, -1.3734, 391.408, 219.554,
		5, 3, 0.956, -0.067, 0.07, 0.998, 976.258, 7.568,
		0, 1, 0.956, -0.067, 0.07, 0.998, 1020.05, 56.65,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.35864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.35129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.45084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.08916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.797, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.06339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.669, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.20864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.20129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.30084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 332.93916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.647, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 366.91339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.519, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.236, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.1, 56.3,
		4, 5, -1.56354, 0.33851, -0.36022, -1.08999, 1082.55464, 112.95173,
		3, 4, -0.01967, -0.91511, 1.42775, -0.10223, 558.60153, 170.39565,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.70041, 99.00898,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.33916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 611.047, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.31339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.919, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.586, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.45, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.35864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.35129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.45084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.08916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.797, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.06339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.669, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1081.80864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 557.80129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 768.90084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 332.53916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.247, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 366.51339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.119, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 964.836, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1008.7, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1081.80864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 557.80129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 768.90084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 332.53916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.247, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 366.51339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.119, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 964.836, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1008.7, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.35864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.35129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.45084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.08916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.797, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.06339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.669, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.56354, 0.33851, -0.36022, -1.08999, 1082.55464, 112.95173,
		3, 4, -0.01967, -0.91511, 1.42775, -0.10223, 558.60153, 170.39565,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.70041, 99.00898,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.33916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 611.047, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.31339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.919, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.586, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.45, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.20864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.20129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.30084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 332.93916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.647, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 366.91339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.519, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.236, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.1, 56.3,
		4, 5, -1.56384, 0.33853, -0.36026, -1.08999, 1082.35864, 112.95155,
		3, 4, -0.01966, -0.91511, 1.42776, -0.10222, 558.35129, 170.39545,
		2, 8, 1.00227, -0.09791, 0.133, 1.393, 769.45084, 99.0114,
		3, 6, -0.11225, -0.90838, 1.45499, -0.25994, 333.08916, 220.77438,
		2, 9, -0.99279, 0.17476, -0.231, -1.3804, 610.797, 174.59,
		6, 7, 0.20072, 0.82925, -1.41611, 0.40651, 367.06339, 173.41987,
		2, 10, -0.98647, 0.20424, -0.2716, -1.372, 384.669, 221.924,
		5, 3, 0.954, -0.07, 0.073, 0.997, 965.386, 7.396,
		0, 1, 0.954, -0.07, 0.073, 0.997, 1009.25, 56.3,
		4, 5, -1.41747, 0.28211, -0.30556, -1.10156, 522.13522, 101.87823,
		3, 4, -0.25399, -0.88102, 1.51153, -0.54239, 17.93548, 223.17377,
		2, 8, 1.0528, 0, 0, 1.4, 237.85, 74.9,
		3, 6, -0.84564, 0.35101, -0.61152, -1.28893, 162.28548, 406.51501,
		2, 9, 0.41375, 0.96752, -1.2866, 0.5502, 49.249, 157.937,
		1, 2, 0.815, 0.58, -0.58, 0.815, 481.41, -24.205,
		0, 1, 0.815, 0.58, -0.58, 0.815, 488.35, 21.25,
		4, 5, -1.40174, 0.3345, -0.34595, -1.08955, 525.78418, 96.01093,
		3, 4, -0.25269, -0.88153, 1.54627, -0.55733, 16.66283, 229.29169,
		2, 8, 1.05175, -0.04527, 0.0602, 1.3986, 241.267, 79.781,
		3, 6, -0.87502, 0.271, -0.48927, -1.34082, 141.56202, 423.59854,
		2, 9, 0.32216, 1.00227, -1.3328, 0.4284, 52.084, 165.468,
		1, 2, 0.49486, 0.86882, -0.86882, 0.49486, 532.5378, -29.5937,
		0, 1, 0.865, 0.501, -0.501, 0.865, 485.45, 17.7,
		4, 5, -1.38855, 0.38114, -0.38211, -1.07714, 529.71324, 100.13453,
		3, 4, -0.2543, -0.88173, 1.5724, -0.5736, 16.96412, 244.65599,
		2, 8, 1.04964, -0.08738, 0.1162, 1.3958, 244.825, 93.629,
		3, 6, -0.89527, 0.19474, -0.37216, -1.37823, 122.84315, 447.33991,
		2, 9, 0.23477, 1.02648, -1.365, 0.3122, 55.893, 182.413,
		1, 2, 0.12552, 0.99199, -0.99199, 0.12552, 575.7156, -7.6639,
		0, 1, 0.906, 0.424, -0.424, 0.906, 483.4, 24.4,
		4, 5, -1.37557, 0.42461, -0.41584, -1.06547, 529.69095, 98.99266,
		3, 4, -0.25722, -0.88069, 1.59242, -0.59045, 14.45654, 254.24387,
		2, 8, 1.04543, -0.12528, 0.1666, 1.3902, 244.677, 101.579,
		3, 6, -0.90734, 0.12316, -0.26169, -1.40253, 102.0932, 462.95308,
		2, 9, 0.15266, 1.04122, -1.3846, 0.203, 56.361, 193.719,
		1, 2, -0.2419, 0.96993, -0.96993, -0.2419, 603.9128, 21.0296,
		0, 1, 0.936, 0.352, -0.352, 0.936, 478.2, 26.05,
		4, 5, -1.36464, 0.46367, -0.44599, -1.05268, 531.90939, 101.65343,
		3, 4, -0.26129, -0.879, 1.60619, -0.60706, 15.08041, 266.86915,
		2, 8, 1.04017, -0.15897, 0.2114, 1.3832, 246.714, 112.537,
		3, 6, -0.91395, 0.05621, -0.15802, -1.41799, 85.36277, 479.98045,
		2, 9, 0.0758, 1.04964, -1.3958, 0.1008, 59.52, 208.109,
		1, 2, -0.61348, 0.78945, -0.78945, -0.61348, 622.85795, 67.06595,
		0, 1, 0.959, 0.284, -0.284, 0.959, 475.8, 31.6,
		4, 5, -1.35376, 0.49848, -0.47283, -1.04151, 532.16211, 105.25631,
		3, 4, -0.26602, -0.87846, 1.61493, -0.62144, 14.74355, 279.29982,
		2, 8, 1.03596, -0.1895, 0.252, 1.3776, 246.974, 123.524,
		3, 6, -0.91604, -0.00519, -0.06262, -1.42599, 68.86618, 495.38595,
		2, 9, 0.00526, 1.0528, -1.4, 0.007, 61.305, 222.28,
		1, 2, -0.84473, 0.53526, -0.53526, -0.84473, 622.68345, 109.46845,
		0, 1, 0.975, 0.223, -0.223, 0.975, 472.15, 38,
		4, 5, -1.34554, 0.52963, -0.49649, -1.02956, 531.62367, 94.59841,
		3, 4, -0.2711, -0.87686, 1.61703, -0.63397, 14.43261, 276.53023,
		2, 8, 1.03069, -0.21582, 0.287, 1.3706, 246.269, 119.569,
		3, 6, -0.91363, -0.06013, 0.02306, -1.42646, 53.81758, 494.16941,
		2, 9, -0.0579, 1.05069, -1.3972, -0.077, 62.657, 221.238,
		1, 2, -0.99676, 0.07976, -0.07976, -0.99676, 600.1345, 148.3525,
		0, 1, 0.986, 0.168, -0.168, 0.986, 468.25, 30.05,
		4, 5, -1.33749, 0.55616, -0.51664, -1.01986, 534.21332, 99.9348,
		3, 4, -0.27561, -0.87533, 1.61477, -0.64297, 18.08893, 288.27454,
		2, 8, 1.02543, -0.23899, 0.3178, 1.3636, 248.896, 130.637,
		3, 6, -0.90944, -0.10864, 0.09888, -1.4237, 44.31754, 506.77322,
		2, 9, -0.1137, 1.04648, -1.3916, -0.1512, 67.658, 234.606,
		1, 2, -0.9403, -0.33931, 0.33931, -0.9403, 566.12735, 184.6067,
		0, 1, 0.993, 0.12, -0.12, 0.993, 468.05, 37.85,
		4, 5, -1.33128, 0.57824, -0.53321, -1.01112, 546.89706, 95.1386,
		3, 4, -0.28006, -0.87423, 1.60662, -0.64813, 32.673, 288.44975,
		2, 8, 1.02122, -0.25794, 0.343, 1.358, 261.54, 130.625,
		3, 6, -0.90349, -0.15163, 0.16624, -1.41775, 47.05193, 507.14759,
		2, 9, -0.16318, 1.04017, -1.3832, -0.217, 83.267, 236.328,
		1, 2, -0.57418, -0.81901, 0.81901, -0.57418, 512.1539, 192.3223,
		0, 1, 0.997, 0.079, -0.079, 0.997, 478.45, 35.25,
		4, 5, -1.32578, 0.5964, -0.54696, -1.00474, 551.67709, 99.22116,
		3, 4, -0.28381, -0.87287, 1.59388, -0.64951, 40.10974, 296.08542,
		2, 8, 1.017, -0.27373, 0.364, 1.3524, 266.366, 138.636,
		3, 6, -0.8967, -0.18729, 0.22226, -1.40993, 44.49922, 514.50626,
		2, 9, -0.20424, 1.0328, -1.3734, -0.2716, 91.41, 245.357,
		1, 2, 0.13573, -0.99086, 0.99086, 0.13573, 444.90085, 157.64905,
		0, 1, 0.999, 0.046, -0.046, 0.999, 481.45, 41.15,
		4, 5, -1.32177, 0.61041, -0.55733, -0.99884, 555.55183, 97.20015,
		3, 4, -0.2866, -0.87188, 1.57502, -0.6451, 47.53627, 295.91578,
		2, 8, 1.01385, -0.28531, 0.3794, 1.3482, 270.259, 139.667,
		3, 6, -0.88996, -0.21744, 0.26971, -1.40178, 43.33133, 513.91375,
		2, 9, -0.23899, 1.02543, -1.3636, -0.3178, 99.299, 246.472,
		1, 2, 0.88421, -0.46765, 0.46765, 0.88421, 425.693, 56.33305,
		0, 1, 1, 0.021, -0.021, 1, 484, 40.55,
		4, 5, -1.31942, 0.6202, -0.56462, -0.99527, 557.67368, 90.05847,
		3, 4, -0.28779, -0.87069, 1.55075, -0.63466, 53.92972, 288.77575,
		2, 8, 1.01069, -0.29373, 0.3906, 1.344, 272.334, 134.671,
		3, 6, -0.88329, -0.24211, 0.30861, -1.39329, 42.54827, 506.22007,
		2, 9, -0.26741, 1.01806, -1.3538, -0.3556, 105.934, 240.523,
		1, 2, 1, 0.003, -0.003, 1, 453.299, 1.354,
		0, 1, 1, 0.003, -0.003, 1, 485.2, 34.45
	];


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
			var t:Float = (f - 1) / (255 / ref - 1);
			if(t > 1) t = 1;
			r = Std.int(cr + (255 - cr) * t);
			g = Std.int(cg + (255 - cg) * t);
			b = Std.int(cb + (255 - cb) * t);
		}
		return (a << 24) | (r << 16) | (g << 8) | b;
	}


	static inline var CHAIN_PART:Int = 12;
	static inline var SINGLE_SHIFT:Int = 12;
	static inline var CHAIN_PITCH:Int = 69;
	static inline var CHAIN_TILE:String = 'iVBORw0KGgoAAAANSUhEUgAAAEcAAAAjCAYAAADG1RdTAAAEkklEQVR42tWZuY8cRRTGf9XTs57dBWyDDzDCSCALZERAQgRagUghISFHxIiIACEhcmJIAAnJEQFXgDDiDyBAIuGwwAIJhDm0Zpe1d2d3eroI5ivzXPQcfc3MlvTUPT3VXVVffe+o9xztNCdps/no2soi2gAiZ37Nju/GABju/bzAScYM6IBTwFGBFCbfAY7ovQ6wFo3v1f8A2Acy/fbR1d7vSHJgOMOcOwWb6JsEx5kPrgNd4ClgQwvqAQ8At2vwVNIFVg04RwrA8frGgRY70O8A1MDcD4G/JBnQB7YF7L6e/6Z7gMvAlTaZE/qvAM8CzwHHgIcExjK1HNgT4A74GvhcoCYC8yPgkjZrWFWfg3R1fRL43uy218enSV5Sxn1jOKZfHqneNHlZ61mJ7NYNOxZoHksSMSvR9RTwppC3k/JLJpOAznT9FXjGaMNNZEgneJZENiI1iCZizYZshm/YZfuS/yUlTEaRR70beBq4KMC6IoYPL7yiQbpacHh+FLhDAIW2BpwD7poyscPQAtg/C5wd2c11C45fkskOxNJgv4JLPzAea2C80bo2ymu3Gw860wrBkWtJld4GPhRTAwB7ug4KXHsXeF5yoiCGqarK3oIzj1B/FsB/Bz4rsamZYpnTNdk/1jalS6BOGbAF/CmblppAb9w5KvRJzHPXxo7lNZGuSmUve7KpyHVLatM34cHA2J8sOlJ8A5wHXmxgXn7aUWBR3qLqooYCcrWG55zIOBdRNo8Gt8Dt6dzUawkoX5KtTanRUOwl9noOeEn3u/L1GMrb3f0HOCsaP9yWns+Recigvwd8aoLcyu1W4AMTi/hDLBnwLnB8kkt8XHTqmV3oKEI+YSLnkGY41zCtF8W6DvAY8ALwHXCL1nyTWm2anIt9npo4aJ5qUlal6nqpTPZ0xRyfSnkr35IxnMlrLDIyzWfoMw+jOpC4yHsNTLzT13x3lfU7rlinFcamC9gxGzoE7/AxcMHELXZjrpsg8LreuwZcBV4TOHkNT+MmgbMItlrWvgW8DvxR4VudNiealjg+uBpqFtRkX8eEy5IvgU+kJveaLEFYeFH021W/A809a+BEXmh72zw+xJF3sBV/S4J96cqerBgmB5Vbi8AJ+d5QFhoAtxX0a8QJOAVCFBwdhlEiaodRleEJTeiwZwGdXPhF4CuzOfa/wuR6XHUItN1QwDSsESGPqypUrVZUTbxfA94AzkwyF8kMEqh8HvhiwkKXqQoxruoQ/n9HibJgx/637k6JgTA24ySj5HuvgGWxvfENxkx+xlO9GyPBVl0AXmVUEe1EoN2QMpN1xlCeBB4BHmVUx7pTu3A/o8rELEa6bOxRBdgrwC+ymdtKxV4C3gd+Ykqls26tPKjlKqOy8H3Ag8A9Sm+clYs+zahaUJc1Q+MgMhMY7gqEbxUvXdXzH4EfTP9dEzBOLSxUpXl84CsaaF1e7ZgAOmMOd8Ez9Mx9yn+VVgtGXzFNX4sLyaltAbCp65Ykn2HOM1Vcmjw6WN32FXLTSUHCyRmj6kt8o2jTfJUFzeOY4Aqe+wIVrWKLfBk2lGn/AgMwVmf/X6a0AAAAAElFTkSuQmCC';
	static inline var CHAIN_ONE:String = 'iVBORw0KGgoAAAANSUhEUgAAAEcAAAAjCAYAAADG1RdTAAAFJUlEQVR42s2ay48bRRDGf+2x197daAkLBAKCQB6QB0IIJG7AIXDgBoIDXDggceU/QMkB/gqugIQ4gBSBkOBETpyIFIl3BFIE4RFINmGzXtvj5uCvQ2k0j56xZ5OWWjMet7urvq6u+qrGjnaaU2+z+cy1FSXaAGLKzjW7visAMNz7nQKnU7CgA/YAtwikIHwC9PW7BFjJrO81fgRsAxN99pmrvb+qPgXSCJmTnE30iwTHmQlXgR7wDPC0FBoADwHrWryr3gOWDTj9HHC85hhJ2bE+B6DG5j4F/lKfAENgQ8Bu6/lvugc4B1xo03LC+CXgReBlYDdwTGDcTG0KbAlwB5wBPheoHYF5CvhWm5XOu2BX1+PAd2a3vSav6tOavWiOtGDcNHP0qvob0qdfpmysj0mBvcBLwP3G8Tp9v1MBw0WM8yWfU1nLetk6dcBJdOaPAc8KbV+iQFF08AVgVkUSX7BhNASwU+VWmoDzBHBAVlMlnKuhrGtgRUUbsBCe1W3wm0HkTp8FfjbRZ6yeAE8C+0uUTU1IH5mINTbRaAU40ibZbAJOFSjBor4AThhQbDQ4CjycYblj40gnAmCoqw3pAewB8HgOnxoBz6v7hhZ5HRxXMshlzminxk5dFkFbyVnrG/V527mC53dHgpNqTCfPRXRr5ChbxuRjfMRt2t1rEVGwUyNf8mb9gchlsJolWc4dkeDulZyX8lKerjn7iRYKC+8yCoZnXTHhMnCCoq8pVJ4Sk75dacXAMOezwEfAxSoqX2DV92jO4NPQMTsYmfq8LkryNvAvsGY5j5N5J4bmh+d90X3rl3oN/NSWdjQp+P4McAV4B3hXa4wjedd+KbSuCDqQ7C8AT0X6nDHwp/zbLs3hg+UcabmksJyJRN7kZwnwqL7/MoK7ZEN1B3gOeBV4QPqkFX4023qywFyHPJ2TnVZFAV/CPUJkwiSIMW1J448Db7UVgbst0f465K1nFK7b1nSdZI6tW4CM182w7kQxgJY52MQIdAk4DXxqwmudzNvWd+rK6MsKc90SRzlvKxPuogLBV8DHwNdy3M4cs5iWFnGUGhudlIHzSc2s/CBwuCQSeBMFfzQKh5RgQ2ueVvi0iWhseTVEsw+AO4FHzNGaAA+q4FYl4w/qybyl3RD/TxoymFcjCc9PlNVKzPHqsLj8KPitNyNlPFlVz4k9Vl3tWKwJ9yRsn/xC9zTjmF2mBOsa+L++5l2qcRo60m0yj0O2lbaYNtQxGjUMqb6GXFlqELtmtpI4NyeIDYtHmdWZ+0pAt4zPuWrADgCumrDuJVs/x1It23aZyBhqwYduVMkiFpxX1IOyQx3LK8YRewPOwMgTMuWVDDhOACYFvMnr+1sjIqa/EeAUZdDL6mvcHK2yWtgUnNgM2hXskq9phYtg5dkwvg38YvSZC5yg0ChTf/ERu+EWpHQTq806+XAk3wc+kyxpEc+osxuhHHmI2cu8gQHE5VhKHniLULgsVyNHJpvFe+A9caFfy8hnE2G7qp88xuxNxB7gLjHVA6qu1dnNWLmayHoBOK9AsAH8DnwPfMis+F/6pnMR5t2Ro92t4tNh4F7gPvV9Am51AVaTmvQhFNs3mZVizytl+QP4R89/UgoTxl/j/xcAlf+6mMfhuRKzRmCsCbR9zIregTEvyQIH5r5r0gkLRiCTQymXAn/LEjZ1v8msoH+5oj7lSuRtxXLyzrlvkMh1ctIBZxisrzFH3qb5Jgq1XeTKWpnLhNQ6KYOr8GML/ZfXf9klwz3bjPSgAAAAAElFTkSuQmCC';

	static var CHAIN:Array<Float> = [
		1982.8, 639.5, 2246.0, 524.8, 2509.2, 110.2,
		1980.0, 612.3, 2432.8, 508.1, 2885.6, 103.9,
		2002.4, 311.0, 2601.9, 339.8, 3201.5, 98.6,
		2017.3, 215.7, 2648.3, 231.9, 3279.2, 98.2,
		2021.9, 209.2, 2653.9, 224.1, 3286.0, 99.0,
		2025.3, 204.6, 2658.0, 217.1, 3290.6, 99.6,
		2014.5, 188.3, 2652.1, 198.9, 3289.7, 99.5,
		1715.9, 219.0, 2335.4, 235.3, 2954.9, 111.7,
		1434.9, 246.9, 2037.0, 265.0, 2639.2, 123.1,
		1171.0, 273.1, 1756.9, 293.5, 2342.8, 133.8,
		924.0, 297.0, 1494.6, 315.4, 2065.1, 143.9,
		693.8, 318.7, 1250.3, 341.0, 1806.8, 153.3,
		480.9, 338.3, 1024.2, 360.1, 1567.6, 162.0,
		285.3, 356.2, 816.5, 383.1, 1347.7, 169.9,
		106.6, 372.0, 626.6, 399.7, 1146.6, 177.3,
		-48.5, 379.9, 466.2, 405.3, 980.9, 180.8,
		-180.7, 379.9, 334.0, 405.3, 848.7, 180.8,
		-297.3, 379.9, 217.4, 405.3, 732.1, 180.8,
		-398.5, 379.9, 116.2, 405.3, 630.9, 180.8,
		-484.1, 379.9, 30.6, 405.3, 545.3, 180.8,
		-554.1, 379.9, -39.4, 405.3, 475.3, 180.8,
		-608.5, 379.9, -93.8, 405.3, 420.9, 180.8,
		-647.3, 379.9, -132.6, 405.3, 382.1, 180.8,
		-670.7, 379.9, -156.0, 405.3, 358.7, 180.8,
		-678.5, 379.9, -163.8, 405.3, 350.9, 180.8,
		118.8, 690.8, 333.3, 749.8, 477.2, 407.9,
		145.7, 662.4, 354.9, 656.1, 524.4, 360.8,
		170.5, 635.2, 427.3, 577.2, 567.8, 317.6,
		193.3, 609.4, 431.5, 482.7, 607.4, 278.2,
		214.0, 585.4, 482.2, 489.5, 643.2, 242.5,
		232.7, 563.2, 510.6, 456.4, 675.2, 210.7,
		249.7, 542.8, 499.9, 447.4, 703.3, 182.6,
		264.9, 524.4, 533.3, 387.4, 727.7, 158.3,
		278.1, 508.1, 543.7, 363.2, 748.2, 137.9,
		289.6, 493.9, 563.7, 371.0, 764.8, 121.3,
		299.2, 482.0, 570.6, 336.6, 777.5, 108.6,
		306.9, 472.0, 537.0, 412.3, 786.6, 99.6
	];

	static function makeChainTile(table:Array<Int>):BitmapData
	{
		var chains:Int = chainCount();
		var tile:BitmapData = BitmapData.fromBytes(haxe.crypto.Base64.decode((chains == 1 || chains == 3) ? CHAIN_ONE : CHAIN_TILE));
		if(chains == 1 || chains == 3)
		{
			// taller canvas so a single chain sits above or below the middle
			var placed:BitmapData = new BitmapData(tile.width, tile.height + SINGLE_SHIFT, true, 0);
			placed.copyPixels(tile, tile.rect, new Point(0, chains == 1 ? 0 : SINGLE_SHIFT));
			tile.dispose();
			tile = placed;
		}
		var col:Int = CHAIN_PART < table.length ? table[CHAIN_PART] : -1;
		if(col >= 0)
			tile.colorTransform(tile.rect, new openfl.geom.ColorTransform(0, 0, 0, 1, (col >> 16) & 0xFF, (col >> 8) & 0xFF, col & 0xFF, 0));
		return tile;
	}

	public static inline var CHAINS_KEY:String = 'Chains';

	public static function chainCount():Int
	{
		if(ClientPrefs.sawColors == null || !ClientPrefs.sawColors.exists(CHAINS_KEY)) return 2;
		var n:Null<Int> = Std.parseInt(ClientPrefs.sawColors.get(CHAINS_KEY));
		return (n == null || n < 0 || n > 3) ? 2 : n;
	}

	public static inline var ALPHA_KEY:String = 'ChainAlpha';

	public static function chainAlpha():Int
	{
		if(ClientPrefs.sawColors == null || !ClientPrefs.sawColors.exists(ALPHA_KEY)) return 100;
		var n:Null<Int> = Std.parseInt(ClientPrefs.sawColors.get(ALPHA_KEY));
		return (n == null || n < 10 || n > 100) ? 100 : n;
	}

	static inline function chainBend(i:Int, axis:Int):Float
	{
		return CHAIN[i * 6 + 2 + axis] - (CHAIN[i * 6 + axis] + CHAIN[i * 6 + 4 + axis]) * 0.5;
	}

	// frames that are not traced on the arm have their sag blended so it does not jump
	static function chainCurve(i:Int):Array<Float>
	{
		var q:Array<Float> = [for (j in 0...6) CHAIN[i * 6 + j]];
		if(i >= 2 && i < FIRE_COUNT) return q;

		for (axis in 0...2)
		{
			var bend:Float;
			if(i < FIRE_COUNT)
				bend = lerp(chainBend(0, axis), axis == 0 ? -45 : 45, Math.min(i / 3, 1));
			else
				bend = lerp(chainBend(FIRE_COUNT, axis), chainBend(FIRE_COUNT + PREPARE_COUNT - 1, axis), (i - FIRE_COUNT) / (PREPARE_COUNT - 1));

			q[2 + axis] = (q[axis] + q[4 + axis]) * 0.5 + bend;
		}
		return q;
	}

	static function drawChains(target:BitmapData, a:Int, b:Int, k:Float, dx:Float, dy:Float, tile:BitmapData, clip:Rectangle):Void
	{
		if(tile == null || chainCount() < 1) return;

		var qa:Array<Float> = chainCurve(a);
		var qb:Array<Float> = chainCurve(b);
		var q:Array<Float> = [for (j in 0...6) lerp(qa[j], qb[j], k)];
		var xs:Array<Float> = [], ys:Array<Float> = [];
		for (i in 0...101)
		{
			var s:Float = i / 100;
			var r:Float = 1 - s;
			xs.push(r * r * q[0] + 2 * r * s * q[2] + s * s * q[4]);
			ys.push(r * r * q[1] + 2 * r * s * q[3] + s * s * q[5]);
		}
		drawLinks(target, xs, ys, dx, dy, tile, clip);

		var alpha:Int = chainAlpha();
		if(alpha < 100)
			target.colorTransform(clip != null ? clip : target.rect, new openfl.geom.ColorTransform(1, 1, 1, alpha / 100));
	}

	static function along(p:Array<Float>, len:Array<Float>, v:Float):Float
	{
		var i:Int = 1;
		while(i < len.length - 1 && len[i] < v) i++;
		var seg:Float = len[i] - len[i - 1];
		return seg <= 0 ? p[i] : p[i - 1] + (p[i] - p[i - 1]) * (v - len[i - 1]) / seg;
	}

	static function drawLinks(target:BitmapData, xs:Array<Float>, ys:Array<Float>, dx:Float, dy:Float, tile:BitmapData, clip:Rectangle):Void
	{
		var len:Array<Float> = [0];
		for (i in 1...xs.length)
			len.push(len[i - 1] + Math.sqrt(Math.pow(xs[i] - xs[i - 1], 2) + Math.pow(ys[i] - ys[i - 1], 2)));
		var total:Float = len[len.length - 1];
		// fixed spacing measured from the saw, the last link is cut where it meets the arm
		var u:Float = total - CHAIN_PITCH * 0.5;
		while(u > -tile.width / 2)
		{
			var from:Float = Math.max(Math.min(u - 12, total - 24), 0);
			var to:Float = Math.min(Math.max(u + 12, 24), total);
			var tx:Float = along(xs, len, to) - along(xs, len, from);
			var ty:Float = along(ys, len, to) - along(ys, len, from);
			var d:Float = Math.sqrt(tx * tx + ty * ty);
			tx /= d;
			ty /= d;
			var cut:Int = Std.int(Math.max(tile.width / 2 - u, 0));
			if(cut >= tile.width) break;

			var link:BitmapData = tile;
			if(cut > 0)
			{
				link = new BitmapData(tile.width - cut, tile.height, true, 0);
				link.copyPixels(tile, new Rectangle(cut, 0, link.width, link.height), new Point(0, 0));
			}
			var m:Matrix = new Matrix();
			m.translate(cut - tile.width / 2, -tile.height / 2);
			m.concat(new Matrix(tx, ty, -ty, tx, along(xs, len, u) + dx, along(ys, len, u) + dy));
			target.draw(link, m, null, null, clip, true);
			if(cut > 0) link.dispose();
			u -= CHAIN_PITCH;
		}
	}


	public static function frameCount():Int
	{
		return Std.int(FRAMES.length / 10);
	}

	public static function frameName(i:Int):String
	{
		if(i < FIRE_COUNT) return 'kb_attack_animation_fire' + StringTools.lpad(Std.string(i), '0', 4);
		return 'kb_attack_animation_prepare' + StringTools.lpad(Std.string(i - FIRE_COUNT), '0', 4);
	}

	public static function frameRect(i:Int):Array<Int>
	{
		var f:Int = i * 10;
		return [FRAMES[f + 2], FRAMES[f + 3], FRAMES[f + 4], FRAMES[f + 5], FRAMES[f + 6], FRAMES[f + 7]];
	}

	static var embeddedBitmap:BitmapData = null;

	public static function loadSpritemap():BitmapData
	{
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

	public static function drawFrame(i:Int, target:BitmapData, x:Int, y:Int, pieces:Map<String, BitmapData>):Void
	{
		var f:Int = i * 10;
		var first:Int = FRAMES[f];
		var count:Int = FRAMES[f + 1];
		var clip:Rectangle = new Rectangle(x, y, FRAMES[f + 4], FRAMES[f + 5]);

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


	public static inline var EXPORT_NAME:String = 'attackv6';
	public static inline var UNI_FIRE:Int = 20;
	public static inline var UNI_PREPARE:Int = 12;
	public static inline var UNI_COUNT:Int = 32;
	public static inline var UNI_SHEET_W:Int = 4096;
	public static inline var UNI_SHEET_H:Int = 4096;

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

	static var UNI_T:Array<Float> = [
		0, 1, 2, 3, 4, 5, 6, 6.85, 7.73, 8.58, 9.4, 10.19, 10.94, 11.65, 12.3, 12.89, 13.42, 13.86, 14.22, 14.48, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36
	];

	static inline function lerp(a:Float, b:Float, k:Float):Float
	{
		return a + (b - a) * k;
	}

	// the spinning blades cannot be blended between rotations, only their center moves
	static function spinMatrix(oa:Int, ob:Int, fa:Int, fb:Int, k:Float, piece:BitmapData, originX:Float, originY:Float):Matrix
	{
		var hw:Float = SPIN_X;
		var hh:Float = SPIN_Y;
		var ax:Float = OPS[oa + 2] * hw + OPS[oa + 4] * hh + OPS[oa + 6] + FRAMES[fa + 6];
		var ay:Float = OPS[oa + 3] * hw + OPS[oa + 5] * hh + OPS[oa + 7] + FRAMES[fa + 7];
		var bx:Float = OPS[ob + 2] * hw + OPS[ob + 4] * hh + OPS[ob + 6] + FRAMES[fb + 6];
		var by:Float = OPS[ob + 3] * hw + OPS[ob + 5] * hh + OPS[ob + 7] + FRAMES[fb + 7];
		var o:Int = k < 0.5 ? oa : ob;
		return new Matrix(OPS[o + 2], OPS[o + 3], OPS[o + 4], OPS[o + 5],
			lerp(ax, bx, k) - OPS[o + 2] * hw - OPS[o + 4] * hh - originX,
			lerp(ay, by, k) - OPS[o + 3] * hw - OPS[o + 5] * hh - originY);
	}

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
			if(Std.int(OPS[oa]) == SPIN_SPRITE)
			{
				target.draw(piece, spinMatrix(oa, ob, fa, fb, k, piece, originX, originY), null, null, null, true);
				continue;
			}
			var m:Matrix = new Matrix(lerp(OPS[oa + 2], OPS[ob + 2], k), lerp(OPS[oa + 3], OPS[ob + 3], k),
				lerp(OPS[oa + 4], OPS[ob + 4], k), lerp(OPS[oa + 5], OPS[ob + 5], k),
				lerp(FRAMES[fa + 6] + OPS[oa + 6], FRAMES[fb + 6] + OPS[ob + 6], k) - originX,
				lerp(FRAMES[fa + 7] + OPS[oa + 7], FRAMES[fb + 7] + OPS[ob + 7], k) - originY);
			target.draw(piece, m, null, null, null, true);
		}
	}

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

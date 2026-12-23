package;

import animateatlas.AtlasFrameMaker;
import flixel.math.FlxPoint;
import flixel.graphics.frames.FlxFrame.FlxFrameAngle;
import openfl.geom.Rectangle;
import flixel.math.FlxRect;
import haxe.xml.Access;
import openfl.system.System;
import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import openfl.utils.AssetType;
import openfl.utils.Assets as OpenFlAssets;
import lime.utils.Assets;
import flixel.FlxSprite;
#if MODS_ALLOWED
import sys.io.File;
import sys.FileSystem;
#end
import flixel.graphics.FlxGraphic;
import flixel.util.FlxDestroyUtil;
import openfl.display.BitmapData;

import flash.media.Sound;
#if (sys && MODS_ALLOWED && cpp)
import lime.media.AudioBuffer;
import lime.media.vorbis.VorbisFile;
#end

using StringTools;

class Paths
{
	inline public static var SOUND_EXT = #if web "mp3" #else "ogg" #end;
	inline public static var VIDEO_EXT = "mp4";

	#if MODS_ALLOWED
	public static var ignoreModFolders:Array<String> = [
		'characters',
		'custom_events',
		'custom_notetypes',
		'data',
		'songs',
		'music',
		'sounds',
		'videos',
		'images',
		'stages',
		'weeks',
		'fonts',
		'scripts',
		'achievements'
	];
	#end

	public static function excludeAsset(key:String) {
		if (!dumpExclusions.contains(key))
			dumpExclusions.push(key);
	}

	public static var dumpExclusions:Array<String> = [];
	static function disposeGraphicPlus(key:String, obj:FlxGraphic):Void
	{
		if (obj == null) return;
		@:privateAccess
		{
			obj.persist = false;
			obj.destroyOnNoUse = true;
			if (obj.bitmap != null && obj.bitmap.__texture != null)
			{
				obj.bitmap.__texture.dispose();
				obj.bitmap.__texture = null;
			}
			OpenFlAssets.cache.removeBitmapData(key);
			FlxG.bitmap._cache.remove(key);
			FlxG.bitmap.removeByKey(key);
			FlxG.bitmap.remove(obj);
			obj.dump();
			if (obj.bitmap != null)
			{
				obj.bitmap.disposeImage();
				FlxDestroyUtil.dispose(obj.bitmap);
			}
			obj.bitmap = null;
			obj.destroy();
		}
	}

	public static function clearUnusedMemory() {
		// clear non local assets in the tracked assets list
		var keys:Array<String> = [for (k in currentTrackedAssets.keys()) k];
		for (key in keys) {
			// if it is not currently contained within the used local assets
			if (!localTrackedAssets.contains(key) && !dumpExclusions.contains(key)) {
				var obj:FlxGraphic = currentTrackedAssets.get(key);
				if (obj != null) {
					disposeGraphicPlus(key, obj);
					currentTrackedAssets.remove(key);
				}
			}
		}
		// run the garbage collector for good measure lmfao
		System.gc();
	}

	// define the locally tracked assets
	public static var localTrackedAssets:Array<String> = [];
	public static function clearStoredMemory(?cleanUnused:Bool = false) {
		// clear anything not in the tracked assets list
		@:privateAccess
		var cachedKeys:Array<String> = [for (k in FlxG.bitmap._cache.keys()) k];
		for (key in cachedKeys)
		{
			@:privateAccess
			var obj:FlxGraphic = FlxG.bitmap._cache.get(key);
			if (obj != null && !currentTrackedAssets.exists(key)) {
				disposeGraphicPlus(key, obj);
			}
		}

		// clear all sounds that are cached
		for (key in currentTrackedSounds.keys()) {
			if (!localTrackedAssets.contains(key) 
			&& !dumpExclusions.contains(key) && key != null) {
				Assets.cache.clear(key);
				currentTrackedSounds.remove(key);
			}
		}	
		// flags everything to be cleared out next unused memory clear
		localTrackedAssets = [];
		seenInUse = new Map<String, Bool>();
		dropPendingBitmaps();
		openfl.Assets.cache.clear("songs");
		animateatlas.live.LiveAtlas.clearCache();
		System.gc();
	}

	static public var currentModDirectory:String = '';
	static public var currentLevel:String;
	static public function setCurrentLevel(name:String)
	{
		currentLevel = name.toLowerCase();
	}

	public static function getPath(file:String, type:AssetType, ?library:Null<String> = null)
	{
		if (library != null)
			return getLibraryPath(file, library);

		if (currentLevel != null)
		{
			var levelPath:String = '';
			if(currentLevel != 'shared') {
				levelPath = getLibraryPathForce(file, currentLevel);
				if (OpenFlAssets.exists(levelPath, type))
					return levelPath;
			}

			levelPath = getLibraryPathForce(file, "shared");
			if (OpenFlAssets.exists(levelPath, type))
				return levelPath;
		}

		return getPreloadPath(file);
	}

	static public function getLibraryPath(file:String, library = "preload")
	{
		return if (library == "preload" || library == "default") getPreloadPath(file); else getLibraryPathForce(file, library);
	}

	inline static function getLibraryPathForce(file:String, library:String)
	{
		var returnPath = '$library:assets/$library/$file';
		return returnPath;
	}

	inline public static function getPreloadPath(file:String = '')
	{
		return 'assets/$file';
	}

	inline static public function file(file:String, type:AssetType = TEXT, ?library:String)
	{
		return getPath(file, type, library);
	}

	inline static public function txt(key:String, ?library:String)
	{
		return getPath('data/$key.txt', TEXT, library);
	}

	inline static public function xml(key:String, ?library:String)
	{
		return getPath('data/$key.xml', TEXT, library);
	}

	inline static public function json(key:String, ?library:String)
	{
		return getPath('data/$key.json', TEXT, library);
	}

	inline static public function lua(key:String, ?library:String)
	{
		return getPath('$key.lua', TEXT, library);
	}

	static public function video(key:String)
	{
		#if MODS_ALLOWED
		var file:String = modsVideo(key);
		if(FileSystem.exists(file)) {
			return file;
		}
		#end
		return 'assets/videos/$key.$VIDEO_EXT';
	}

	static public function sound(key:String, ?library:String):Dynamic
	{
		var sound:Sound = returnSound('sounds', key, library);
		return sound;
	}
	
	inline static public function soundRandom(key:String, min:Int, max:Int, ?library:String)
	{
		return sound(key + FlxG.random.int(min, max), library);
	}

	inline static public function music(key:String, ?library:String):Dynamic
	{
		var file:Sound = returnSound('music', key, library);
		return file;
	}

	inline static public function voices(song:String):Any
	{
		var songKey:String = '${song.toLowerCase().replace(' ', '-')}/Voices';
		var voices = returnSound('songs', songKey);
		return voices;
	}

	inline static public function voicesCLASSIC(song:String):Any
	{
		var songKey:String = '${song.toLowerCase().replace(' ', '-')}/Voices-classic';
		var voices = returnSound('songs', songKey);
		return voices;
	}

	inline static public function voicesOLD(song:String):Any
	{
		var songKey:String = '${song.toLowerCase().replace(' ', '-')}/Voices-old';
		var voices = returnSound('songs', songKey);
		return voices;
	}

	inline static public function inst(song:String):Any
	{
		var songKey:String = '${song.toLowerCase().replace(' ', '-')}/Inst';
		var inst = returnSound('songs', songKey);
		return inst;
	}

	inline static public function instOLD(song:String):Any
	{
		var songKey:String = '${song.toLowerCase().replace(' ', '-')}/Inst-old';
		var inst = returnSound('songs', songKey);
		return inst;
	}

	inline static public function image(key:String, ?library:String):FlxGraphic
	{
		// streamlined the assets process more
		var returnAsset:FlxGraphic = returnGraphic(key, library);
		return returnAsset;
	}
	
	static public function getTextFromFile(key:String, ?ignoreMods:Bool = false):String
	{
		#if sys
		#if MODS_ALLOWED
		if (!ignoreMods && FileSystem.exists(modFolders(key)))
			return File.getContent(modFolders(key));
		#end

		if (FileSystem.exists(getPreloadPath(key)))
			return File.getContent(getPreloadPath(key));

		if (currentLevel != null)
		{
			var levelPath:String = '';
			if(currentLevel != 'shared') {
				levelPath = getLibraryPathForce(key, currentLevel);
				if (FileSystem.exists(levelPath))
					return File.getContent(levelPath);
			}

			levelPath = getLibraryPathForce(key, 'shared');
			if (FileSystem.exists(levelPath))
				return File.getContent(levelPath);
		}
		#end
		return Assets.getText(getPath(key, TEXT));
	}

	inline static public function font(key:String)
	{
		#if MODS_ALLOWED
		var file:String = modsFont(key);
		if(FileSystem.exists(file)) {
			return file;
		}
		#end
		return 'assets/fonts/$key';
	}

	inline static public function fileExists(key:String, type:AssetType, ?ignoreMods:Bool = false, ?library:String)
	{
		#if MODS_ALLOWED
		if(FileSystem.exists(mods(currentModDirectory + '/' + key)) || FileSystem.exists(mods(key))) {
			return true;
		}
		#end
		
		if(OpenFlAssets.exists(Paths.getPath(key, type))) {
			return true;
		}
		return false;
	}

	inline static public function getSparrowAtlas(key:String, ?library:String):FlxAtlasFrames
	{
		#if MODS_ALLOWED
		var imageLoaded:FlxGraphic = returnGraphic(key);
		var xmlExists:Bool = false;
		if(FileSystem.exists(modsXml(key))) {
			xmlExists = true;
		}

		return FlxAtlasFrames.fromSparrow((imageLoaded != null ? imageLoaded : image(key, library)), (xmlExists ? File.getContent(modsXml(key)) : file('images/$key.xml', library)));
		#else
		return FlxAtlasFrames.fromSparrow(image(key, library), file('images/$key.xml', library));
		#end
	}


	inline static public function getPackerAtlas(key:String, ?library:String)
	{
		#if MODS_ALLOWED
		var imageLoaded:FlxGraphic = returnGraphic(key);
		var txtExists:Bool = false;
		if(FileSystem.exists(modsTxt(key))) {
			txtExists = true;
		}

		return FlxAtlasFrames.fromSpriteSheetPacker((imageLoaded != null ? imageLoaded : image(key, library)), (txtExists ? File.getContent(modsTxt(key)) : file('images/$key.txt', library)));
		#else
		return FlxAtlasFrames.fromSpriteSheetPacker(image(key, library), file('images/$key.txt', library));
		#end
	}

	inline static public function formatToSongPath(path:String) {
		return path.toLowerCase().replace(' ', '-');
	}

	// completely rewritten asset loading? fuck!
	static var pendingBitmaps:Map<String, BitmapData> = new Map<String, BitmapData>();
	static var loadingBitmaps:Map<String, Bool> = new Map<String, Bool>();
	public static var PREFETCH_ENABLED:Bool = false;
	public static function prefetchImage(key:String):Void
	{
		if (!PREFETCH_ENABLED) return;
		#if MODS_ALLOWED
		if (key == null || currentTrackedAssets.exists(key) || pendingBitmaps.exists(key) || loadingBitmaps.exists(key)) return;
		var path:String = modsImages(key);
		if (!FileSystem.exists(path)) return;
		loadingBitmaps.set(key, true);
		var future = BitmapData.loadFromFile(path);
		future.onComplete(function(bmd:BitmapData) {
			loadingBitmaps.remove(key);
			if (bmd == null) return;
			if (currentTrackedAssets.exists(key)) { bmd.dispose(); return; }
			pendingBitmaps.set(key, bmd);
		});
		future.onError(function(e:Dynamic) {
			loadingBitmaps.remove(key);
		});
		#end
	}

	static function dropPendingBitmaps():Void
	{
		warmKeys = [];
		for (key in pendingBitmaps.keys())
		{
			var b:BitmapData = pendingBitmaps.get(key);
			if (b != null) b.dispose();
		}
		pendingBitmaps = new Map<String, BitmapData>();
	}

	public static function uploadToGPU(bmd:BitmapData):Void
	{
		if (!CACHE_ON_GPU || bmd == null) return;
		@:privateAccess {
			if (bmd.image == null) return;
			bmd.lock();
			if (bmd.__texture == null) {
				bmd.image.premultiplied = true;
				bmd.getTexture(FlxG.stage.context3D);
			}
			bmd.getSurface();
			bmd.disposeImage();
			bmd.image.data = null;
			bmd.image = null;
			bmd.readable = true;
		}
	}

	public static var WARM_SPACING:Float = 0.4;
	static var warmKeys:Array<String> = [];
	static var nextWarmAt:Float = 0;

	public static function warmImage(key:String):Void
	{
		if (!PREFETCH_ENABLED) { returnGraphic(key); return; }
		#if MODS_ALLOWED
		if (key == null || currentTrackedAssets.exists(key) || warmKeys.contains(key)) return;
		if (!FileSystem.exists(modsImages(key))) { returnGraphic(key); return; }
		warmKeys.push(key);
		prefetchImage(key);
		#else
		returnGraphic(key);
		#end
	}

	public static function uploadWarmStep():Bool
	{
		if (warmKeys.length == 0) return false;
		var now:Float = haxe.Timer.stamp();
		if (now < nextWarmAt) return false;
		for (key in warmKeys)
		{
			if (currentTrackedAssets.exists(key)) { warmKeys.remove(key); return false; }
			if (!pendingBitmaps.exists(key)) continue;
			warmKeys.remove(key);
			returnGraphic(key);
			nextWarmAt = haxe.Timer.stamp() + WARM_SPACING;
			return true;
		}
		return false;
	}

	public static function hasWarmPending():Bool
	{
		return warmKeys.length > 0;
	}

	public static function warmUploadReady():Bool
	{
		if (warmKeys.length == 0 || haxe.Timer.stamp() < nextWarmAt) return false;
		for (key in warmKeys)
			if (currentTrackedAssets.exists(key) || pendingBitmaps.exists(key)) return true;
		return false;
	}

	public static var currentTrackedAssets:Map<String, FlxGraphic> = [];
	public static function returnGraphic(key:String, ?library:String) {
		#if MODS_ALLOWED
		if(FileSystem.exists(modsImages(key))) {
			if(!currentTrackedAssets.exists(key)) {
				var newBitmap:BitmapData = pendingBitmaps.get(key);
				if (newBitmap != null) pendingBitmaps.remove(key);
				else newBitmap = BitmapData.fromFile(modsImages(key));
				if (CACHE_ON_GPU && newBitmap != null) {
					uploadToGPU(newBitmap);
					#if cpp
					if (allowForcedGC && (newBitmap.width * newBitmap.height * 4) / 1048576 >= GC_AFTER_BIG_MB) cpp.vm.Gc.run(true);
					#end
				}
				var newGraphic:FlxGraphic = FlxGraphic.fromBitmapData(newBitmap, false, key);
				currentTrackedAssets.set(key, newGraphic);
				
			}
			localTrackedAssets.push(key);
			return currentTrackedAssets.get(key);
		}
		#end
		var path = getPath('images/$key.png', IMAGE, library);
		if (OpenFlAssets.exists(path, IMAGE)) {
			if(!currentTrackedAssets.exists(key)) {
				var newGraphic:FlxGraphic = FlxG.bitmap.add(path, false, key);
				if (CACHE_ON_GPU && newGraphic != null && newGraphic.bitmap != null && newGraphic.width * newGraphic.height * 4 / 1048576 >= ASSET_GPU_MIN_MB) uploadToGPU(newGraphic.bitmap);
				currentTrackedAssets.set(key, newGraphic);
			}
			localTrackedAssets.push(key);
			return currentTrackedAssets.get(key);
		}
		trace('oh no its returning null NOOOO');
		return null;
	}

	public static function purgeOrphanTextGraphics():Int
	{
		var dead:Array<String> = [];
		@:privateAccess
		for (key in FlxG.bitmap._cache.keys())
		{
			if (!isGeneratedTextKey(key)) continue;
			var g:FlxGraphic = FlxG.bitmap._cache.get(key);
			if (g != null && g.useCount <= 0 && !currentTrackedAssets.exists(key))
				dead.push(key);
		}
		for (key in dead)
		{
			var g:FlxGraphic = null;
			@:privateAccess
			{
				g = FlxG.bitmap._cache.get(key);
				FlxG.bitmap._cache.remove(key);
			}
			if (g != null)
			{
				g.persist = false;
				if (g.bitmap != null) g.destroy();
			}
		}
		return dead.length;
	}

	static function isGeneratedTextKey(key:String):Bool
	{
		if (key.length < 5 || key.indexOf('text') != 0) return false;
		for (i in 4...key.length)
		{
			var c:Int = key.charCodeAt(i);
			if (c < 48 || c > 57) return false;
		}
		return true;
	}

	static var seenInUse:Map<String, Bool> = new Map<String, Bool>();
	public static function sweepUnusedGraphics(?minMB:Float = 2):Int
	{
		var dead:Array<String> = [];
		for (key in currentTrackedAssets.keys())
		{
			var g:FlxGraphic = currentTrackedAssets.get(key);
			if (g == null || g.bitmap == null) { dead.push(key); continue; }
			if (g.useCount > 0) { seenInUse.set(key, true); continue; }
			if (!seenInUse.exists(key) || dumpExclusions.contains(key)) continue;
			if (g.width * g.height * 4 / 1048576 >= minMB) dead.push(key);
		}
		for (key in dead)
		{
			seenInUse.remove(key);
			removeGraphic(key);
		}
		return dead.length;
	}

	public static function removeGraphic(key:String):Void
	{
		if (key == null) return;
		var obj:FlxGraphic = currentTrackedAssets.get(key);
		@:privateAccess
		{
			openfl.Assets.cache.removeBitmapData(key);
			FlxG.bitmap._cache.remove(key);
		}
		if (obj != null && obj.bitmap != null)
		{
			obj.persist = false;
			obj.destroy();
		}
		currentTrackedAssets.remove(key);
		while (localTrackedAssets.remove(key)) {}
	}

	public static var LITE_ENABLED:Bool = false;
	public static var LITE_VIEW:Float = 2.0;
	public static var LITE_MIN:Float = 0.25;
	public static var LITE_BAKE_ALLOWED:Bool = false;

	public static function liteLog(line:String):Void
	{
		trace(line);
		#if sys
		try
		{
			var out = sys.io.File.append('memlog.txt', false);
			out.writeString(line + '\n');
			out.close();
		}
		catch (e:Dynamic) {}
		#end
	}

	public static function bakeCharacterLite(key:String, jsonScale:Float):Void
	{
		#if (sys && MODS_ALLOWED && cpp)
		if (key == null || !LITE_BAKE_ALLOWED) return;
		var f:Float = liteFactor(jsonScale);
		if (f >= 1 || !FileSystem.exists(modsXml(key)) || !FileSystem.exists(modsImages(key))) return;
		var cache:String = liteCachePath(key, f);
		if (cache != null && !FileSystem.exists(cache)) liteBake(key, f, cache);
		#end
	}

	public static var liteFx:Float = 1;
	public static var liteFy:Float = 1;
	public static var liteOrigW:Float = 0;
	public static var liteOrigH:Float = 0;

	static var liteInfo:Map<String, LiteInfo> = new Map<String, LiteInfo>();
	static var liteBaking:Map<String, Bool> = new Map<String, Bool>();

	public static function liteFactor(jsonScale:Float):Float
	{
		if (!LITE_ENABLED || jsonScale <= 0) return 1;
		var need:Float = jsonScale * LITE_VIEW;
		if (need > 0.85) return 1;
		var f:Float = Math.ceil(need * 8) / 8;
		if (f < LITE_MIN) f = LITE_MIN;
		return f;
	}

	public static function getSparrowAtlasLite(key:String, f:Float):FlxAtlasFrames
	{
		#if (sys && MODS_ALLOWED && cpp)
		if (!LITE_ENABLED || f >= 1 || key == null) return null;
		var imgPath:String = modsImages(key);
		var xmlPath:String = modsXml(key);
		if (!FileSystem.exists(imgPath) || !FileSystem.exists(xmlPath)) return null;
		var cache:String = liteCachePath(key, f);
		if (cache == null) return null;
		if (!FileSystem.exists(cache))
		{
			liteBake(key, f, cache);
			if (!FileSystem.exists(cache)) return null;
		}

		var liteKey:String = key + '#lite' + Std.int(f * 1000);
		var info:LiteInfo = liteInfo.get(liteKey);
		if (info == null)
		{
			var o:Array<Int> = pngSize(imgPath);
			var n:Array<Int> = pngSize(cache);
			if (o == null || n == null || o[0] <= 0 || o[1] <= 0 || n[0] <= 0 || n[1] <= 0) return null;
			try
			{
				info = liteRewriteXml(File.getContent(xmlPath), n[0] / o[0], n[1] / o[1]);
			}
			catch (e:Dynamic) { return null; }
			if (info.w0 <= 0 || info.h0 <= 0) return null;
			liteInfo.set(liteKey, info);
			liteLog('[LITE] using small atlas: ' + key + ' ' + o[0] + 'x' + o[1] + ' -> ' + n[0] + 'x' + n[1] + ' (saves ' + Math.round((o[0] * o[1] - n[0] * n[1]) * 4 / 1048576) + ' MB)');
		}

		var g:FlxGraphic = currentTrackedAssets.get(liteKey);
		if (g == null || g.bitmap == null)
		{
			var bmd:BitmapData = pendingBitmaps.get(liteKey);
			if (bmd != null) pendingBitmaps.remove(liteKey);
			else bmd = BitmapData.fromFile(cache);
			if (bmd == null) return null;
			liteToGPU(bmd);
			g = FlxGraphic.fromBitmapData(bmd, false, liteKey);
			currentTrackedAssets.set(liteKey, g);
		}
		localTrackedAssets.push(liteKey);

		liteFx = info.fx;
		liteFy = info.fy;
		liteOrigW = info.w0;
		liteOrigH = info.h0;
		return FlxAtlasFrames.fromSparrow(g, info.xml);
		#else
		return null;
		#end
	}

	public static function prefetchCharacterImage(key:String, jsonScale:Float):Void
	{
		#if (sys && MODS_ALLOWED && cpp)
		if (key == null) return;
		var f:Float = liteFactor(jsonScale);
		if (f < 1 && FileSystem.exists(modsXml(key)) && FileSystem.exists(modsImages(key)))
		{
			var cache:String = liteCachePath(key, f);
			if (cache != null)
			{
				if (FileSystem.exists(cache))
				{
					liteDecodeInBackground(key + '#lite' + Std.int(f * 1000), cache);
					return;
				}
			}
		}
		#end
		prefetchImage(key);
	}

	#if (sys && MODS_ALLOWED && cpp)
	static function liteDecodeInBackground(storeKey:String, path:String):Void
	{
		if (currentTrackedAssets.exists(storeKey) || pendingBitmaps.exists(storeKey) || loadingBitmaps.exists(storeKey)) return;
		loadingBitmaps.set(storeKey, true);
		var future = BitmapData.loadFromFile(path);
		future.onComplete(function(bmd:BitmapData) {
			loadingBitmaps.remove(storeKey);
			if (bmd == null) return;
			if (currentTrackedAssets.exists(storeKey)) { bmd.dispose(); return; }
			pendingBitmaps.set(storeKey, bmd);
		});
		future.onError(function(e:Dynamic) {
			loadingBitmaps.remove(storeKey);
		});
	}

	static function liteCachePath(key:String, f:Float):String
	{
		try
		{
			var st = FileSystem.stat(modsImages(key));
			var safe:String = key.replace('/', '__').replace('\\', '__');
			return 'cache_lite/' + safe + '_' + Std.int(f * 1000) + '_' + st.size + '_' + Std.int(st.mtime.getTime() / 1000) + '.png';
		}
		catch (e:Dynamic) {}
		return null;
	}

	static function pngSize(path:String):Array<Int>
	{
		try
		{
			var fi = File.read(path, true);
			var h = fi.read(24);
			fi.close();
			return [(h.get(16) << 24) | (h.get(17) << 16) | (h.get(18) << 8) | h.get(19),
				(h.get(20) << 24) | (h.get(21) << 16) | (h.get(22) << 8) | h.get(23)];
		}
		catch (e:Dynamic) {}
		return null;
	}

	static inline function liteScaleAttr(n:Xml, att:String, k:Float):Void
	{
		if (n.exists(att)) n.set(att, Std.string(Math.round(Std.parseFloat(n.get(att)) * k * 1000) / 1000));
	}

	static function liteRewriteXml(src:String, fx:Float, fy:Float):LiteInfo
	{
		var root:Xml = Xml.parse(src).firstElement();
		var w0:Float = 0;
		var h0:Float = 0;
		var first:Bool = true;
		for (sub in root.elementsNamed('SubTexture'))
		{
			var rot:Bool = sub.exists('rotated') && sub.get('rotated') == 'true';
			if (first)
			{
				first = false;
				w0 = Std.parseFloat(sub.exists('frameWidth') ? sub.get('frameWidth') : sub.get('width'));
				h0 = Std.parseFloat(sub.exists('frameHeight') ? sub.get('frameHeight') : sub.get('height'));
			}
			liteScaleAttr(sub, 'x', fx);
			liteScaleAttr(sub, 'y', fy);
			liteScaleAttr(sub, 'width', rot ? fy : fx);
			liteScaleAttr(sub, 'height', rot ? fx : fy);
			liteScaleAttr(sub, 'frameX', fx);
			liteScaleAttr(sub, 'frameY', fy);
			liteScaleAttr(sub, 'frameWidth', fx);
			liteScaleAttr(sub, 'frameHeight', fy);
		}
		return {fx: fx, fy: fy, w0: w0, h0: h0, xml: root.toString()};
	}

	static function liteToGPU(newBitmap:BitmapData):Void
	{
		uploadToGPU(newBitmap);
	}

	static function liteBake(key:String, f:Float, dst:String):Void
	{
		if (!LITE_BAKE_ALLOWED || liteBaking.exists(dst)) return;
		liteBaking.set(dst, true);
		try
		{
			var t0:Float = haxe.Timer.stamp();
			var bmd:BitmapData = BitmapData.fromFile(modsImages(key));
			if (bmd == null || bmd.image == null) return;
			var nw:Int = Std.int(Math.max(1, Math.round(bmd.width * f)));
			var nh:Int = Std.int(Math.max(1, Math.round(bmd.height * f)));
			var out:lime.graphics.Image = liteResize(bmd.image, nw, nh);
			bmd.dispose();
			if (!FileSystem.exists('cache_lite')) FileSystem.createDirectory('cache_lite');
			var bytes = out.encode(lime.graphics.ImageFileFormat.PNG);
			sys.io.File.saveBytes(dst + '.tmp', bytes);
			FileSystem.rename(dst + '.tmp', dst);
			System.gc();
			liteLog('[LITE] created small atlas for ' + key + ' (' + Math.round((haxe.Timer.stamp() - t0) * 10) / 10 + ' s, one time only)');
		}
		catch (e:Dynamic) { liteLog('[LITE] could not create small atlas for ' + key + ': ' + e); }
	}

	static function liteResize(src:lime.graphics.Image, nw:Int, nh:Int):lime.graphics.Image
	{
		if (src.format != lime.graphics.PixelFormat.RGBA32) src.format = lime.graphics.PixelFormat.RGBA32;
		var sw:Int = src.width;
		var sh:Int = src.height;
		var pm:Bool = src.premultiplied;
		var sd = src.data;
		var buf = new lime.graphics.ImageBuffer(new lime.utils.UInt8Array(nw * nh * 4), nw, nh);
		buf.format = lime.graphics.PixelFormat.RGBA32;
		buf.premultiplied = false;
		var out = new lime.graphics.Image(buf);
		var od = buf.data;
		var sx:Float = sw / nw;
		var sy:Float = sh / nh;
		for (dy in 0...nh)
		{
			var y0:Float = dy * sy;
			var y1:Float = y0 + sy;
			var iy0:Int = Std.int(y0);
			var iy1:Int = Std.int(Math.ceil(y1));
			if (iy1 > sh) iy1 = sh;
			for (dx in 0...nw)
			{
				var x0:Float = dx * sx;
				var x1:Float = x0 + sx;
				var ix0:Int = Std.int(x0);
				var ix1:Int = Std.int(Math.ceil(x1));
				if (ix1 > sw) ix1 = sw;
				var sr:Float = 0;
				var sg:Float = 0;
				var sb:Float = 0;
				var sa:Float = 0;
				var tw:Float = 0;
				var yy:Int = iy0;
				while (yy < iy1)
				{
					var wy:Float = (y1 < yy + 1 ? y1 : yy + 1) - (y0 > yy ? y0 : yy);
					var xx:Int = ix0;
					while (xx < ix1)
					{
						var wx:Float = (x1 < xx + 1 ? x1 : xx + 1) - (x0 > xx ? x0 : xx);
						var w:Float = wx * wy;
						tw += w;
						var p:Int = (yy * sw + xx) * 4;
						var a:Int = sd[p + 3];
						if (a != 0)
						{
							sa += w * a;
							var k:Float = pm ? w : w * a / 255;
							sr += sd[p] * k;
							sg += sd[p + 1] * k;
							sb += sd[p + 2] * k;
						}
						xx++;
					}
					yy++;
				}
				var o:Int = (dy * nw + dx) * 4;
				if (sa > 0)
				{
					var inv:Float = 255 / sa;
					var r:Int = Std.int(sr * inv + 0.5);
					var g:Int = Std.int(sg * inv + 0.5);
					var b:Int = Std.int(sb * inv + 0.5);
					var al:Int = Std.int(sa / tw + 0.5);
					od[o] = r > 255 ? 255 : r;
					od[o + 1] = g > 255 ? 255 : g;
					od[o + 2] = b > 255 ? 255 : b;
					od[o + 3] = al > 255 ? 255 : al;
				}
			}
		}
		return out;
	}
	#end

	public static var GC_AFTER_BIG_MB:Float = 64;
	static var lastBigKeys:Map<String, Bool> = new Map<String, Bool>();
	public static var allowForcedGC:Bool = false;
	public static var lastMemEvent:String = '';
	public static var lastMemEventAt:Float = 0;
	static var lastAllKeys:Map<String, Bool> = new Map<String, Bool>();
	static var lastTexCountForSample:Int = 0;
	public static var ASSET_GPU_MIN_MB:Float = 100;
	public static var CACHE_ON_GPU:Bool = true;
	public static var songStreamed:Bool = false;
	public static var STREAM_LONG_SONGS:Bool = false;
	public static var STREAM_MIN_BYTES:Int = 15 * 1024 * 1024;
	static var nextTickAt:Float = 0;
	public static var MEM_GUARD_GFX_MB:Float = 0;
	public static var MEM_GUARD_HEAP_MB:Float = 0;

	public static var SOFT_GFX_MB:Float = 0;
	public static var SOFT_HEAP_MB:Float = 0;
	static var lastRelieveAt:Float = 0;
	static var lastRelieveGcAt:Float = 0;

	public static function memoryPressure():Bool
	{
		#if cpp
		var heapMB:Float = cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1048576;
		return (SOFT_HEAP_MB > 0 && heapMB > SOFT_HEAP_MB) || (SOFT_GFX_MB > 0 && graphicsMB() > SOFT_GFX_MB);
		#else
		return false;
		#end
	}

	public static function relieveMemory(?force:Bool = false):Bool
	{
		#if cpp
		var now:Float = haxe.Timer.stamp();
		if (!force && now - lastRelieveAt < 3) return false;
		if (!force && !memoryPressure()) { lastRelieveAt = now; return false; }
		lastRelieveAt = now;
		var freed:Int = sweepUnusedGraphics(0);
		var texts:Int = purgeOrphanTextGraphics();
		var heapMB:Float = cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1048576;
		var heapHigh:Bool = SOFT_HEAP_MB > 0 && heapMB > SOFT_HEAP_MB && now - lastRelieveGcAt > 15;
		if (freed > 0 || heapHigh)
		{
			cpp.vm.Gc.run(true);
			lastRelieveGcAt = now;
		}
		markEvent('memory relief: freed ' + freed + ' graphics, ' + texts + ' text graphics');
		return freed > 0 || texts > 0;
		#else
		return false;
		#end
	}

	static function graphicsMB():Float
	{
		var mb:Float = 0;
		@:privateAccess
		for (key in FlxG.bitmap._cache.keys())
		{
			var g:FlxGraphic = FlxG.bitmap._cache.get(key);
			if (g == null || g.bitmap == null) continue;
			mb += g.width * g.height * 4 / 1048576;
		}
		return mb;
	}

	public static function memTick(songPos:Float):Bool
	{
		#if (cpp && sys)
		var now:Float = haxe.Timer.stamp();
		if (now < nextTickAt) return false;
		nextTickAt = now + 5;
		var heapMB:Float = cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1048576;
		var gMB:Float = graphicsMB();
		var over:Bool = (MEM_GUARD_GFX_MB > 0 && gMB > MEM_GUARD_GFX_MB) || (MEM_GUARD_HEAP_MB > 0 && heapMB > MEM_GUARD_HEAP_MB);
		if (over)
		{
			sweepUnusedGraphics(0);
			cpp.vm.Gc.run(true);
			heapMB = cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1048576;
			gMB = graphicsMB();
			over = (MEM_GUARD_GFX_MB > 0 && gMB > MEM_GUARD_GFX_MB) || (MEM_GUARD_HEAP_MB > 0 && heapMB > MEM_GUARD_HEAP_MB);
		}
		try
		{
			var out = sys.io.File.append('spikes.txt', false);
			out.writeString('[TICK] song ' + Math.round(songPos) + ' | heap ' + Math.round(heapMB) + ' MB (reserved ' + Math.round(cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_RESERVED) / 1048576) + ' MB) | graphics ' + Math.round(gMB) + ' MB | last event: ' + lastMemEvent + (over ? ' | MEMORY GUARD: leaving the song' : '') + '\n');
			out.close();
		}
		catch (e:Dynamic) {}
		return over;
		#else
		return false;
		#end
	}

	public static function markEvent(tag:String):Void
	{
		lastMemEvent = tag;
		lastMemEventAt = haxe.Timer.stamp();
	}

	public static function memTrace(tag:String):Void
	{
		lastMemEvent = tag;
		lastMemEventAt = haxe.Timer.stamp();
		#if cpp
		var heapMB:Float = cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1048576;

		var texCount:Int = 0;
		var texMB:Float = 0;
		var biggestKey:String = '';
		var biggestMB:Float = 0;
		var curBig:Map<String, Bool> = new Map<String, Bool>();
		var newBig:Array<String> = [];
		var allKeys:Map<String, Bool> = new Map<String, Bool>();
		var newKeys:Array<String> = [];
		var ramCopies:Int = 0;
		var ramCopyMB:Float = 0;
		var ramBig:Array<String> = [];
		@:privateAccess
		for (key in FlxG.bitmap._cache.keys())
		{
			var g:FlxGraphic = FlxG.bitmap._cache.get(key);
			if (g == null || g.bitmap == null) continue;
			var mb:Float = g.width * g.height * 4 / 1048576;
			if (g.bitmap.image != null) { ramCopies++; ramCopyMB += mb; if (mb >= 8) ramBig.push(key + ' ' + Math.round(mb) + ' MB'); }
			texCount++;
			texMB += mb;
			allKeys.set(key, true);
			if (!lastAllKeys.exists(key)) newKeys.push(key);
			if (mb > biggestMB) { biggestMB = mb; biggestKey = key; }
			if (mb >= 8)
			{
				curBig.set(key, true);
				if (!lastBigKeys.exists(key)) newBig.push(key + ' ' + Math.round(mb) + ' MB');
			}
		}

		var sndCount:Int = 0;
		var sndMB:Float = 0;
		for (key in currentTrackedSounds.keys())
		{
			var snd:Sound = currentTrackedSounds.get(key);
			sndCount++;
			@:privateAccess
			if (snd != null && snd.__buffer != null && snd.__buffer.data != null)
				sndMB += snd.__buffer.data.length / 1048576;
		}

		var line:String = '[MEM] ' + tag + ' | Haxe heap: ' + Math.round(heapMB) + ' MB | graphics: ' + texCount + ' (' + Math.round(texMB) + ' MB, biggest: ' + biggestKey + ' ' + Math.round(biggestMB) + ' MB) | sounds: ' + sndCount + ' (' + Math.round(sndMB) + ' MB decoded) | RAM copies still alive: ' + ramCopies + ' (' + Math.round(ramCopyMB) + ' MB)';
		if (newBig.length > 0) line += ' | new >=8MB: ' + newBig.join(', ');
		if (ramBig.length > 0) line += ' | RAM copies >=8MB: ' + ramBig.join(', ');
		if (newKeys.length >= 300)
		{
			var sample:Array<String> = [];
			var step:Int = Std.int(newKeys.length / 8);
			for (i in 0...8) sample.push(newKeys[i * step]);
			line += ' | +' + newKeys.length + ' gráficos nuevos, ejemplos: ' + sample.join(' ; ');
		}
		lastAllKeys = allKeys;
		lastBigKeys = curBig;
		trace(line);
		#if sys
		try
		{
			var out = sys.io.File.append('memlog.txt', false);
			out.writeString(line + '\n');
			out.close();
		}
		catch (e:Dynamic) {}
		#end
		#end
	}

	#if (sys && MODS_ALLOWED && cpp)
	static function shouldStream(file:String):Bool
	{
		var dir:String = file.substr(0, file.lastIndexOf('/') + 1);
		var biggest:Int = FileSystem.stat(file).size;
		for (name in ['Inst.ogg', 'Voices.ogg'])
		{
			var sibling:String = dir + name;
			if (FileSystem.exists(sibling))
			{
				var size:Int = FileSystem.stat(sibling).size;
				if (size > biggest) biggest = size;
			}
		}
		return biggest >= STREAM_MIN_BYTES;
	}
	#end

	static function loadSoundFile(file:String, folder:String):Sound
	{
		#if (sys && MODS_ALLOWED && cpp)
		if (STREAM_LONG_SONGS && folder == 'songs')
		{
			try
			{
				if (FileSystem.exists(file) && shouldStream(file))
				{
					var buffer:AudioBuffer = AudioBuffer.fromVorbisFile(VorbisFile.fromFile(file));
					if (buffer != null)
					{
						var streamed:Sound = Sound.fromAudioBuffer(buffer);
						if (streamed != null && streamed.length > 0)
						{
							songStreamed = true;
							trace('streaming long song: ' + file);
							return streamed;
						}
					}
				}
			}
			catch (e:Dynamic)
			{
				trace('streaming failed, using full decode: ' + e);
			}
		}
		#end
		return Sound.fromFile(file);
	}

	public static var currentTrackedSounds:Map<String, Sound> = [];
	public static function returnSound(path:String, key:String, ?library:String) {
		#if MODS_ALLOWED
		var file:String = modsSounds(path, key);
		if(FileSystem.exists(file)) {
			if(!currentTrackedSounds.exists(file)) {
				currentTrackedSounds.set(file, loadSoundFile(file, path));
			}
			localTrackedAssets.push(key);
			return currentTrackedSounds.get(file);
		}
		#end
		var gottenPath:String = getPath('$path/$key.$SOUND_EXT', SOUND, library);	
		gottenPath = gottenPath.substring(gottenPath.indexOf(':') + 1, gottenPath.length);
		if(!currentTrackedSounds.exists(gottenPath)) 
		#if MODS_ALLOWED
			currentTrackedSounds.set(gottenPath, loadSoundFile('./' + gottenPath, path));
		#else
			currentTrackedSounds.set(gottenPath, OpenFlAssets.getSound(getPath('$path/$key.$SOUND_EXT', SOUND, library)));
		#end
		localTrackedAssets.push(key);
		return currentTrackedSounds.get(gottenPath);
	}
	
	#if MODS_ALLOWED
	inline static public function mods(key:String = '') {
		return 'mods/' + key;
	}
	
	inline static public function modsFont(key:String) {
		return modFolders('fonts/' + key);
	}

	inline static public function modsJson(key:String) {
		return modFolders('data/' + key + '.json');
	}

	inline static public function modsVideo(key:String) {
		return modFolders('videos/' + key + '.' + VIDEO_EXT);
	}

	inline static public function modsSounds(path:String, key:String) {
		return modFolders(path + '/' + key + '.' + SOUND_EXT);
	}

	inline static public function modsImages(key:String) {
		return modFolders('images/' + key + '.png');
	}

	inline static public function modsXml(key:String) {
		return modFolders('images/' + key + '.xml');
	}

	inline static public function modsTxt(key:String) {
		return modFolders('images/' + key + '.txt');
	}

	inline static public function modsAchievements(key:String) {
		return modFolders('achievements/' + key + '.json');
	}

	static public function modFolders(key:String) {
		if(currentModDirectory != null && currentModDirectory.length > 0) {
			var fileToCheck:String = mods(currentModDirectory + '/' + key);
			if(FileSystem.exists(fileToCheck)) {
				return fileToCheck;
			}
		}
		return 'mods/' + key;
	}

	static public function getModDirectories():Array<String> {
		var list:Array<String> = [];
		var modsFolder:String = Paths.mods();
		if(FileSystem.exists(modsFolder)) {
			for (folder in FileSystem.readDirectory(modsFolder)) {
				var path = haxe.io.Path.join([modsFolder, folder]);
				if (sys.FileSystem.isDirectory(path) && !Paths.ignoreModFolders.contains(folder) && !list.contains(folder)) {
					list.push(folder);
				}
			}
		}
		return list;
	}
	#end
}

typedef LiteInfo = {fx:Float, fy:Float, w0:Float, h0:Float, xml:String}

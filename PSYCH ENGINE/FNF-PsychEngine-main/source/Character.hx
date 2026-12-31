package;

import animateatlas.AtlasFrameMaker;
import animateatlas.live.LiveAtlas;
import animateatlas.live.LiveSprite;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.effects.FlxTrail;
import flixel.animation.FlxBaseAnimation;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.tweens.FlxTween;
import flixel.util.FlxSort;
import Section.SwagSection;
#if MODS_ALLOWED
import sys.io.File;
import sys.FileSystem;
#end
import openfl.utils.AssetType;
import openfl.utils.Assets;
import haxe.Json;
import haxe.format.JsonParser;

using StringTools;

typedef CharacterFile = {
	var animations:Array<AnimArray>;
	var image:String;
	var scale:Float;
	var sing_duration:Float;
	var healthicon:String;

	var position:Array<Float>;
	var camera_position:Array<Float>;

	var flip_x:Bool;
	var no_antialiasing:Bool;
	var healthbar_colors:Array<Int>;
}

typedef AnimArray = {
	var anim:String;
	var name:String;
	var fps:Int;
	var loop:Bool;
	var indices:Array<Int>;
	var offsets:Array<Int>;
}

class Character extends LiveSprite
{
	public var animOffsets:Map<String, Array<Dynamic>>;
	public var debugMode:Bool = false;

	public var isPlayer:Bool = false;
	public var curCharacter:String = DEFAULT_CHARACTER;

	public var colorTween:FlxTween;
	public var holdTimer:Float = 0;
	public var heyTimer:Float = 0;
	public var specialAnim:Bool = false;
	public var animationNotes:Array<Dynamic> = [];
	public var stunned:Bool = false;
	public var singDuration:Float = 4; //Multiplier of how long a character holds the sing pose
	public var idleSuffix:String = '';
	public var danceIdle:Bool = false; //Character use "danceLeft" and "danceRight" instead of "idle"
	

	public var healthIcon:String = 'face';
	public var animationsArray:Array<AnimArray> = [];

	public var positionArray:Array<Float> = [0, 0];
	public var cameraPosition:Array<Float> = [0, 0];

	public var hasMissAnimations:Bool = false;

	public var liteOffX:Float = 0;
	public var liteOffY:Float = 0;

	//Used on Character Editor
	public var imageFile:String = '';
	public var jsonScale:Float = 1;
	public var noAntialiasing:Bool = false;
	public var originalFlipX:Bool = false;
	public var healthColorArray:Array<Int> = [255, 0, 0];

	public static var DEFAULT_CHARACTER:String = 'bf'; //In case a character is missing, it will use BF on its place
	public static var invalid:Array<String> = [];

	static var embeddedImages:Map<String, String> = [
		'characters/bf-sserafim' => 'embed/bf-sserafim',
		'characters/bf-sserafim-404' => 'embed/bf-sserafim-404'
	];

	// bf-sserafim-404 reuses the JSON and XML of bf-sserafim: only its PNG is different
	static function jsonName(name:String):String
		return name == 'bf-sserafim-404' ? 'bf-sserafim' : name;

	static function embeddedXml(key:String):String
		return (key == 'embed/bf-sserafim-404' ? 'embed/bf-sserafim' : key) + '.xml';

	public static function getEmbeddedFrames(image:String):FlxAtlasFrames
	{
		var key:String = embeddedImages.get(image);
		if(key == null) return null;
		return FlxAtlasFrames.fromSparrow(key + '.png', embeddedXml(key));
	}

	// Swaps the default BF for the one chosen in Visuals and UI
	public static function playerSkin(name:String):String
	{
		if(ClientPrefs.bfSkin == 'Sserafim')
		{
			if(name == 'bf') return 'bf-sserafim';
			// bf-404, bf_404, BF404...
			var low:String = name.toLowerCase();
			if(low.startsWith('bf') && low.indexOf('404') >= 0) return 'bf-sserafim-404';
		}
		return name;
	}

	static function findFile(key:String):String
	{
		#if MODS_ALLOWED
		var modPath:String = Paths.modFolders(key);
		if(FileSystem.exists(modPath)) return modPath;
		if(FileSystem.exists('assets/' + key)) return 'assets/' + key;
		if(FileSystem.exists('assets/shared/' + key)) return 'assets/shared/' + key;
		#else
		if(Assets.exists('assets/' + key)) return 'assets/' + key;
		if(Assets.exists('shared:assets/shared/' + key)) return 'shared:assets/shared/' + key;
		#end
		return null;
	}

	static function readFile(path:String):String
	{
		#if MODS_ALLOWED
		return File.getContent(path);
		#else
		return Assets.getText(path);
		#end
	}

	static function getImage(name:String):String
	{
		try
		{
			var path:String = findFile('characters/' + name + '.json');
			if(path == null) return null;
			var json:Dynamic = Json.parse(readFile(path));
			return json.image;
		}
		catch(e:Dynamic)
		{
			return null;
		}
	}

	public static function getError(name:String):String
	{
		var current:String = 'characters/' + jsonName(name) + '.json';
		try
		{
			var path:String = findFile(current);
			if(path == null) return 'Missing ' + current;

			var json:Dynamic = Json.parse(readFile(path));
			if(json == null || json.image == null || json.position == null || json.camera_position == null)
				return current + ': missing image, position or camera_position';
			if(name == 'bf-sserafim-404') json.image = 'characters/bf-sserafim-404';

			var embedded:String = embeddedImages.get(json.image);
			if(embedded != null)
				return Assets.exists(embedded + '.png') && Assets.exists(embeddedXml(embedded)) ? null : 'Missing embedded ' + json.image;

			var image:String = 'images/' + json.image;
			if(findFile(image + '/Animation.json') != null) return null;
			if(findFile(image + '.png') == null) return 'Missing ' + image + '.png';
			if(findFile(image + '.txt') != null) return null;

			current = image + '.xml';
			path = findFile(current);
			if(path == null) return 'Missing ' + current;

			var root:Xml = Xml.parse(readFile(path)).firstElement();
			if(root == null) return 'Broken ' + current;

			var frameNames:Array<String> = [];
			for (node in root.elementsNamed('SubTexture'))
			{
				for (att in ['name', 'x', 'y', 'width', 'height'])
					if(!node.exists(att)) return current + ': a SubTexture has no "' + att + '"';

				frameNames.push(node.get('name'));
			}
			if(frameNames.length < 1) return current + ': no frames';

			var anims:Array<Dynamic> = json.animations;
			if(anims == null || anims.length < 1) return null;

			var needed:Array<Dynamic> = anims.filter(function(a:Dynamic) return a.anim == 'idle' || a.anim == 'danceLeft');
			if(needed.length < 1) needed = anims;

			for (anim in needed)
			{
				var prefix:String = '' + anim.name;
				for (frame in frameNames)
					if(frame.startsWith(prefix)) return null;
			}
			return current + ': idle animation frames not found';
		}
		catch(e:Dynamic)
		{
			return 'Broken ' + current;
		}
	}

	static function getFallback(name:String):String
	{
		var first:String = name.startsWith('gf') ? 'gf' : DEFAULT_CHARACTER;
		for (other in [first, DEFAULT_CHARACTER, 'gf', 'dad'])
			if(other != name && getError(other) == null) return other;

		return DEFAULT_CHARACTER;
	}

	public function new(x:Float, y:Float, ?character:String = 'bf', ?isPlayer:Bool = false)
	{
		super(x, y);

		#if (haxe >= "4.0.0")
		animOffsets = new Map();
		#else
		animOffsets = new Map<String, Array<Dynamic>>();
		#end
		curCharacter = character;
		this.isPlayer = isPlayer;
		// only while playing, so the Character Editor keeps editing the real bf
		if(Std.isOfType(FlxG.state, PlayState))
		{
			if(isPlayer) curCharacter = playerSkin(curCharacter);
			// any character whose JSON uses the bf-404 sheet
			if(ClientPrefs.bfSkin == 'Sserafim' && getImage(curCharacter) == 'characters/bf-404') curCharacter = 'bf-sserafim-404';
		}
		antialiasing = ClientPrefs.globalAntialiasing;
		var library:String = null;
		switch (curCharacter)
		{
			//case 'your character name in case you want to hardcode them instead':

			default:
				var loadError:String = getError(curCharacter);
				if(loadError != null)
				{
					var message:String = 'Invalid Access To: ' + curCharacter + '\n' + loadError;
					if(invalid.indexOf(message) < 0) invalid.push(message);
					curCharacter = getFallback(curCharacter);
				}

				var characterPath:String = 'characters/' + jsonName(curCharacter) + '.json';
				#if MODS_ALLOWED
				
				
				
				
				var path:String = Paths.modFolders(characterPath);
				if (!FileSystem.exists(path)) {
					path = Paths.getPreloadPath(characterPath);
				}

				if (!FileSystem.exists(path))
				
				
				
				#else
				var path:String = Paths.getPreloadPath(characterPath);
				if (!Assets.exists(path))
				#end
				{
					path = Paths.getPreloadPath('characters/' + DEFAULT_CHARACTER + '.json'); //If a character couldn't be found, change him to BF just to prevent a crash
				}

				#if MODS_ALLOWED
				var rawJson = File.getContent(path);
				#else
				var rawJson = Assets.getText(path);
				#end

				var json:CharacterFile = cast Json.parse(rawJson);
				if(curCharacter == 'bf-sserafim-404') json.image = 'characters/bf-sserafim-404';
				var spriteType = "sparrow";
				//sparrow
				//packer
				//texture
				#if MODS_ALLOWED
				var modTxtToFind:String = Paths.modsTxt(json.image);
				var txtToFind:String = Paths.getPath('images/' + json.image + '.txt', TEXT);
				
				//var modTextureToFind:String = Paths.modFolders("images/"+json.image);
				//var textureToFind:String = Paths.getPath('images/' + json.image, new AssetType();
				
				if (FileSystem.exists(modTxtToFind) || FileSystem.exists(txtToFind) || Assets.exists(txtToFind))
				#else
				if (Assets.exists(Paths.getPath('images/' + json.image + '.txt', TEXT)))
				#end
				{
					
					spriteType = "packer";
					
				}
				
				
				
				
				#if MODS_ALLOWED
				var modAnimToFind:String = Paths.modFolders('images/' + json.image + '/Animation.json');
				var animToFind:String = Paths.getPath('images/' + json.image + '/Animation.json', TEXT);
				
				//var modTextureToFind:String = Paths.modFolders("images/"+json.image);
				//var textureToFind:String = Paths.getPath('images/' + json.image, new AssetType();
				
				if (FileSystem.exists(modAnimToFind) || FileSystem.exists(animToFind) || Assets.exists(animToFind))
				#else
				if (Assets.exists(Paths.getPath('images/' + json.image + '/Animation.json', TEXT)))
				#end
				{
					
					spriteType = "texture";
					
				}
				
				
				
				
				if(embeddedImages.exists(json.image)) spriteType = "embedded";

				var liteFx:Float = 1;
				var liteFy:Float = 1;
				var liteW0:Float = 0;
				var liteH0:Float = 0;

				switch (spriteType){
					
					case "embedded":
						frames = getEmbeddedFrames(json.image);

					case "packer":
						frames = Paths.getPackerAtlas(json.image);
					
					case "sparrow":
						var liteAtlas:FlxAtlasFrames = null;
						var liteF:Float = Paths.liteFactor(json.scale);
						if (liteF < 1) liteAtlas = Paths.getSparrowAtlasLite(json.image, liteF);
						Paths.liteLog('[LITE] ' + curCharacter + ' (' + json.image + '): json scale ' + json.scale + ' -> ' + (liteF < 1 ? 'small atlas possible (' + Math.round(liteF * 100) + '%)' + (liteAtlas != null ? ', USING it' : ', not available this time') : 'stays full size (shown too big to shrink)'));
						if (liteAtlas != null)
						{
							frames = liteAtlas;
							liteFx = Paths.liteFx;
							liteFy = Paths.liteFy;
							liteW0 = Paths.liteOrigW;
							liteH0 = Paths.liteOrigH;
						}
						else
							frames = Paths.getSparrowAtlas(json.image);
					
					case "texture":
						var liveAtlas:LiveAtlas = LiveAtlas.supports(json.image) ? LiveAtlas.get(json.image) : null;
						if (liveAtlas != null)
							setLive(liveAtlas);
						else
							frames = AtlasFrameMaker.construct(json.image);
						
						
				}
				
				imageFile = json.image;

				if(json.scale != 1) {
					jsonScale = json.scale;
					if (liteFx != 1 || liteFy != 1)
					{
						var fw0:Int = Std.int(liteW0);
						var fh0:Int = Std.int(liteH0);
						var s:Float = Std.int(fw0 * jsonScale) / fw0;
						scale.set(s / liteFx, s / liteFy);
						updateHitbox();
						liteOffX = origin.x * (1 - scale.x) - (fw0 * 0.5) * (1 - s);
						liteOffY = origin.y * (1 - scale.y) - (fh0 * 0.5) * (1 - s);
					}
					else
					{
						setGraphicSize(Std.int(width * jsonScale));
						updateHitbox();
					}
				}

				positionArray = json.position;
				cameraPosition = json.camera_position;

				healthIcon = json.healthicon;
				singDuration = json.sing_duration;
				flipX = !!json.flip_x;
				if(json.no_antialiasing) {
					antialiasing = false;
					noAntialiasing = true;
				}

				if(json.healthbar_colors != null && json.healthbar_colors.length > 2)
					healthColorArray = json.healthbar_colors;

				antialiasing = !noAntialiasing;
				if(!ClientPrefs.globalAntialiasing) antialiasing = false;

				animationsArray = json.animations;
				if(animationsArray != null && animationsArray.length > 0) {
					for (anim in animationsArray) {
						var animAnim:String = '' + anim.anim;
						var animName:String = '' + anim.name;
						var animFps:Int = anim.fps;
						var animLoop:Bool = !!anim.loop; //Bruh
						var animIndices:Array<Int> = anim.indices;
						if(live != null) {
							addLabelAnim(animAnim, animName, animFps, animLoop, animIndices); // animName = frame label of the atlas
						} else if(animIndices != null && animIndices.length > 0) {
							animation.addByIndices(animAnim, animName, animIndices, "", animFps, animLoop);
						} else {
							animation.addByPrefix(animAnim, animName, animFps, animLoop);
						}

						if(anim.offsets != null && anim.offsets.length > 1) {
							addOffset(anim.anim, anim.offsets[0], anim.offsets[1]);
						}
					}
				} else {
					quickAnimAdd('idle', 'BF idle dance');
				}
				//trace('Loaded file to character ' + curCharacter);
		}
		originalFlipX = flipX;

		if(animOffsets.exists('singLEFTmiss') || animOffsets.exists('singDOWNmiss') || animOffsets.exists('singUPmiss') || animOffsets.exists('singRIGHTmiss')) hasMissAnimations = true;
		recalculateDanceIdle();
		dance();

		if (isPlayer)
		{
			flipX = !flipX;

			/*// Doesn't flip for BF, since his are already in the right place???
			if (!curCharacter.startsWith('bf'))
			{
				// var animArray
				if(animation.getByName('singLEFT') != null && animation.getByName('singRIGHT') != null)
				{
					var oldRight = animation.getByName('singRIGHT').frames;
					animation.getByName('singRIGHT').frames = animation.getByName('singLEFT').frames;
					animation.getByName('singLEFT').frames = oldRight;
				}

				// IF THEY HAVE MISS ANIMATIONS??
				if (animation.getByName('singLEFTmiss') != null && animation.getByName('singRIGHTmiss') != null)
				{
					var oldMiss = animation.getByName('singRIGHTmiss').frames;
					animation.getByName('singRIGHTmiss').frames = animation.getByName('singLEFTmiss').frames;
					animation.getByName('singLEFTmiss').frames = oldMiss;
				}
			}*/
		}
	}

	override function update(elapsed:Float)
	{
		if(!debugMode && animation.curAnim != null)
		{
			if(heyTimer > 0)
			{
				heyTimer -= elapsed;
				if(heyTimer <= 0)
				{
					if(specialAnim && animation.curAnim.name == 'hey' || animation.curAnim.name == 'cheer')
					{
						specialAnim = false;
						dance();
					}
					heyTimer = 0;
				}
			} else if(specialAnim && animation.curAnim.finished)
			{
				specialAnim = false;
				dance();
			}

			if (!isPlayer)
			{
				if (animation.curAnim.name.startsWith('sing'))
				{
					holdTimer += elapsed;
				}

				if (holdTimer >= Conductor.stepCrochet * 0.001 * singDuration)
				{
					dance();
					holdTimer = 0;
				}
			}

			if(animation.curAnim.finished && animation.getByName(animation.curAnim.name + '-loop') != null)
			{
				playAnim(animation.curAnim.name + '-loop');
			}
		}
		super.update(elapsed);
	}

	public var danced:Bool = false;

	/**
	 * FOR GF DANCING SHIT
	 */
	public function dance()
	{
		if (!debugMode && !specialAnim)
		{
			if(danceIdle)
			{
				danced = !danced;

				if (danced)
					playAnim('danceRight' + idleSuffix);
				else
					playAnim('danceLeft' + idleSuffix);
			}
			else if(animation.getByName('idle' + idleSuffix) != null) {
					playAnim('idle' + idleSuffix);
			}
		}
	}

	public function playAnim(AnimName:String, Force:Bool = false, Reversed:Bool = false, Frame:Int = 0):Void
	{
		specialAnim = false;
		animation.play(AnimName, Force, Reversed, Frame);

		var daOffset = animOffsets.get(AnimName);
		if (animOffsets.exists(AnimName))
		{
			offset.set(daOffset[0] + liteOffX, daOffset[1] + liteOffY);
		}
		else
			offset.set(liteOffX, liteOffY);

		if (curCharacter.startsWith('gf'))
		{
			if (AnimName == 'singLEFT')
			{
				danced = true;
			}
			else if (AnimName == 'singRIGHT')
			{
				danced = false;
			}

			if (AnimName == 'singUP' || AnimName == 'singDOWN')
			{
				danced = !danced;
			}
		}
	}

	public function recalculateDanceIdle() {
		danceIdle = (animation.getByName('danceLeft' + idleSuffix) != null && animation.getByName('danceRight' + idleSuffix) != null);
	}

	public function addOffset(name:String, x:Float = 0, y:Float = 0)
	{
		animOffsets[name] = [x, y];
	}

	public function quickAnimAdd(name:String, anim:String)
	{
		animation.addByPrefix(name, anim, 24, false);
	}
}

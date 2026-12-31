package options;

#if desktop
import Discord.DiscordClient;
#end
import flash.text.TextField;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxGridOverlay;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import lime.utils.Assets;
import flixel.FlxSubState;
import flash.text.TextField;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxSave;
import haxe.Json;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import flixel.input.keyboard.FlxKey;
import flixel.graphics.FlxGraphic;
import Controls;
import Note;
import StrumNote;
import NoteSplash;

using StringTools;

class VisualsUISubState extends BaseOptionsMenu
{
	public var splashes:FlxTypedGroup<NoteSplash>;
	public var notes:FlxTypedGroup<StrumNote>;
	var noteY:Float = 90;
	var baseY:Float = -200;
	var lift:Float = 0;
	var armY:Float = -420;
	var holding:Bool = false;
	var pincers:FlxTypedGroup<FlxSprite>;
	var slideTween:FlxTween;
	var swapTween:FlxTween;
	var missingTxt:FlxText;
	var missingTime:Float = 0;
	var bfGroup:FlxTypedGroup<Character>;
	var bfCache:Map<String, Character> = new Map();

	public function new()
	{
		title = 'Visuals and UI';
		rpcTitle = 'Visuals & UI Settings Menu'; //for Discord Rich Presence

		ClientPrefs.missingAnims = false;
		notes = new FlxTypedGroup<StrumNote>();
		splashes = new FlxTypedGroup<NoteSplash>();
		for (i in 0...4)
		{
			var note:StrumNote = new StrumNote(370 + (560 / 4) * i, -200, i, 0);
			changeNoteSkin(note);
			notes.add(note);

			var splash:NoteSplash = new NoteSplash(0, 0, 0);
			splash.ID = i;
			splash.kill();
			splashes.add(splash);
		}

		var option:Option = new Option('Note Splashes',
			"If unchecked, hitting \"Sick!\" notes won't show particles.",
			'noteSplashes',
			'bool',
			true);
		addOption(option);

		var option:Option = new Option('Hold Covers',
			"If unchecked, hold notes won't show the cover effect while you hold them.",
			'holdCovers',
			'bool',
			true);
		addOption(option);

		var option:Option = new Option('Note Skin:',
			"Choose the skin of your arrows and notes.\nSongs that define their own skin keep it.",
			'noteSkin',
			'string',
			'Default',
			ClientPrefs.skinList(ClientPrefs.ARROW_FOLDER));
		addOption(option);
		option.onChange = onChangeNoteSkin;

		var option:Option = new Option('Splash Skin:',
			"Choose the skin of the note splashes.\nSongs that define their own skin keep it.",
			'splashSkin',
			'string',
			'Default',
			ClientPrefs.skinList(ClientPrefs.SPLASH_FOLDER));
		addOption(option);
		option.onChange = onChangeSplashSkin;

		var option:Option = new Option('Boyfriend:',
			"Choose which Boyfriend you play as.\nOnly replaces the default BF.",
			'bfSkin',
			'string',
			'Default',
			['Default', 'Sserafim']);
		addOption(option);
		option.onChange = updateBfPreview;

		// created before super(), which already calls changeSelection()
		bfGroup = new FlxTypedGroup<Character>();

		var option:Option = new Option('Health Bar Lerp',
			"How fast the health bar slides to its new value. 0 = off (instant), higher = faster.",
			'healthBarLerp',
			'int',
			12);
		option.scrollSpeed = 8;
		option.minValue = 0;
		option.maxValue = 20;
		option.changeValue = 2;
		addOption(option);

		var option:Option = new Option('Hurt note transparency',
			"Allows you to customise how opaque the hurt notes are to allow you to read charts easier.",
			'hurtNoteAlpha',
			'percent',
			1);
		option.scrollSpeed = 1.6;
		option.minValue = 0.0;
		option.maxValue = 1;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);

		var option:Option = new Option('Hide HUD',
			'If checked, hides most HUD elements.',
			'hideHud',
			'bool',
			false);
		addOption(option);
		
		var option:Option = new Option('Time Bar:',
			"What should the Time Bar display?",
			'timeBarType',
			'string',
			'Time Left',
			['Time Left', 'Time Elapsed', 'Song Name', 'Disabled']);
		addOption(option);

		var option:Option = new Option('Flashing Lights',
			"Uncheck this if you're sensitive to flashing lights!",
			'flashing',
			'bool',
			true);
		addOption(option);

		var option:Option = new Option('Camera Zooms',
			"If unchecked, the camera won't zoom in on a beat hit.",
			'camZooms',
			'bool',
			true);
		addOption(option);

		var option:Option = new Option('Score Text Zoom on Hit',
			"If unchecked, disables the Score text zooming\neverytime you hit a note.",
			'scoreZoom',
			'bool',
			true);
		addOption(option);

		var option:Option = new Option('Health Bar Transparency',
			'How much transparent should the health bar and icons be.',
			'healthBarAlpha',
			'percent',
			1);
		option.scrollSpeed = 1.6;
		option.minValue = 0.0;
		option.maxValue = 1;
		option.changeValue = 0.1;
		option.decimals = 1;
		addOption(option);
		
		#if !mobile
		var option:Option = new Option('FPS Counter',
			'If unchecked, hides FPS Counter.',
			'showFPS',
			'bool',
			true);
		addOption(option);
		option.onChange = onChangeFPSCounter;
		#end

		pincers = new FlxTypedGroup<FlxSprite>();
		for (i in 0...4)
		{
			var pincer:FlxSprite = new FlxSprite();
			pincer.antialiasing = ClientPrefs.globalAntialiasing;
			setPincer(pincer, false);
			pincer.visible = (i == 0 || i == 3);
			pincers.add(pincer);
		}

		super();
		add(notes);
		add(pincers);
		add(splashes);
		add(bfGroup);

		missingTxt = new FlxText(10, 22, FlxG.width - 20, ClientPrefs.MISSING_TEXT, 16);
		missingTxt.setFormat(Paths.font('vcr.ttf'), 16, FlxColor.RED, LEFT, OUTLINE, FlxColor.BLACK);
		missingTxt.scrollFactor.set();
		missingTxt.visible = false;
		add(missingTxt);
		updatePreview();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if(ClientPrefs.missingAnims)
		{
			ClientPrefs.missingAnims = false;
			missingTime = 4;
		}
		if(missingTime > 0) missingTime -= elapsed;
		missingTxt.visible = missingTime > 0;
		updatePreview();

		// idle in loop
		if(bfGroup.visible)
			for (bf in bfGroup.members)
				if(bf.animation.curAnim != null && bf.animation.curAnim.finished) bf.dance();
	}

	// Shows only the chosen Boyfriend
	function updateBfPreview()
	{
		var name:String = (ClientPrefs.bfSkin == 'Sserafim') ? 'bf-sserafim' : 'bf';
		for (old in bfGroup.members) old.exists = (old == bfCache.get(name));
		if(bfCache.exists(name)) return; // already loaded, just show it

		var bf:Character = new Character(0, 0, name, true);
		bfCache.set(name, bf);
		bf.scrollFactor.set();
		bf.dance();

		// Same placement as in game (position, offsets and scale from its own JSON), shrunk to fit the menu
		var shrink:Float = 0.75;
		var left:Float = bf.positionArray[0] - bf.offset.x + bf.origin.x * (1 - bf.scale.x);
		var top:Float = bf.positionArray[1] - bf.offset.y + bf.origin.y * (1 - bf.scale.y);
		bf.scale.x *= shrink;
		bf.scale.y *= shrink;
		bf.x = 800 + left * shrink + bf.offset.x - bf.origin.x * (1 - bf.scale.x);
		bf.y = -60 + top * shrink + bf.offset.y - bf.origin.y * (1 - bf.scale.y);
		bfGroup.add(bf);
	}

	override function destroy()
	{
		if(slideTween != null) slideTween.cancel();
		if(swapTween != null) swapTween.cancel();
		super.destroy();
	}

	function setPincer(pincer:FlxSprite, open:Bool)
	{
		pincer.loadGraphic(Paths.image('hazard/qt-port/' + (open ? 'pincer-open' : 'pincer-close')));
		// 428, 134 = center of the claw mouth inside the image
		pincer.origin.set(428, 134);
		pincer.angle = 90;
	}

	function updatePreview()
	{
		for (i in 0...4)
		{
			var note:StrumNote = notes.members[i];
			var middle:Bool = (i == 1 || i == 2);
			note.x = 370 + 140 * i;
			var centerX:Float = note.x + note.width / 2;
			note.y = baseY + lift;

			var pincer:FlxSprite = pincers.members[i];
			var centerY:Float = note.y + note.height / 2 + (middle ? armY : 0);
			pincer.setPosition(centerX - pincer.origin.x, centerY - pincer.origin.y);
		}
	}

	function slideNotes(target:Float)
	{
		if(slideTween != null) slideTween.cancel();
		var time:Float = Math.abs(target - baseY) / (200 + noteY) / 3;
		slideTween = FlxTween.num(baseY, target, Math.max(time, 0.01), {
			ease: FlxEase.quadInOut,
			onComplete: function(twn:FlxTween) slideTween = null
		}, function(v:Float) baseY = v);
	}

	function startSwap()
	{
		if(swapTween != null) swapTween.cancel();

		if(holding)
		{
			raiseNotes();
			return;
		}

		for (i in 1...3)
		{
			setPincer(pincers.members[i], true);
			pincers.members[i].visible = true;
		}

		swapTween = FlxTween.num(armY, 0, 0.35, {
			ease: FlxEase.quadOut,
			onComplete: function(twn:FlxTween)
			{
				holding = true;
				for (i in 1...3) setPincer(pincers.members[i], false);
				raiseNotes();
			}
		}, function(v:Float) armY = v);
	}

	function raiseNotes()
	{
		swapTween = FlxTween.num(lift, -420, 0.35, {
			ease: FlxEase.quadIn,
			startDelay: 0.15,
			onComplete: function(twn:FlxTween)
			{
				ClientPrefs.missingAnims = false;
				for (note in notes.members) reloadStrum(note);
				lowerNotes();
			}
		}, function(v:Float) lift = v);
	}

	function lowerNotes()
	{
		swapTween = FlxTween.num(lift, 0, 0.4, {
			ease: FlxEase.quadOut,
			onComplete: function(twn:FlxTween) releaseNotes()
		}, function(v:Float) lift = v);
	}

	function releaseNotes()
	{
		swapTween = FlxTween.num(0, -420, 0.35, {
			ease: FlxEase.quadIn,
			startDelay: 0.2,
			onStart: function(twn:FlxTween)
			{
				holding = false;
				for (i in 1...3) setPincer(pincers.members[i], true);
			},
			onComplete: function(twn:FlxTween)
			{
				for (i in 1...3) pincers.members[i].visible = false;
				swapTween = null;
			}
		}, function(v:Float) armY = v);
	}

	var notesShown:Bool = false;
	override function changeSelection(change:Int = 0)
	{
		super.changeSelection(change);

		var optionVar:String = @:privateAccess curOption.variable;

		var showBf:Bool = (optionVar == 'bfSkin');
		if(showBf) updateBfPreview(); // loaded only when needed, to save memory
		bfGroup.visible = showBf;

		switch(optionVar)
		{
			case 'noteSkin', 'splashSkin':
				if(!notesShown) slideNotes(noteY);
				notesShown = true;
				if (optionVar == 'splashSkin' && Math.abs(baseY - noteY) < 25) playNoteSplashes();

			default:
				if(notesShown) slideNotes(-200);
				notesShown = false;
		}
	}

	function onChangeNoteSkin()
	{
		startSwap();
	}

	function reloadStrum(note:StrumNote)
	{
		changeNoteSkin(note);
		note.centerOffsets();
		note.centerOrigin();
	}

	function changeNoteSkin(note:StrumNote)
	{
		note.texture = ClientPrefs.arrowSkinKey(false);
		note.playAnim('static');
	}

	function onChangeSplashSkin()
	{
		ClientPrefs.missingAnims = false;
		playNoteSplashes();
	}

	function playNoteSplashes()
	{
		splashes.forEach(function(splash:NoteSplash)
		{
			var hue:Float = ClientPrefs.arrowHSV[splash.ID][0] / 360;
			var sat:Float = ClientPrefs.arrowHSV[splash.ID][1] / 100;
			var brt:Float = ClientPrefs.arrowHSV[splash.ID][2] / 100;
			splash.revive();
			splash.setupNoteSplash(notes.members[splash.ID].x, baseY, splash.ID, ClientPrefs.splashSkinKey(false), hue, sat, brt);
		});
	}

	#if !mobile
	function onChangeFPSCounter()
	{
		if(Main.fpsVar != null)
			Main.fpsVar.visible = ClientPrefs.showFPS;
	}
	#end
}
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

	public function new()
	{
		title = 'Visuals and UI';
		rpcTitle = 'Visuals & UI Settings Menu'; //for Discord Rich Presence

		// vista previa de las skins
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

		super();
		add(notes);
		add(splashes);
	}

	var notesShown:Bool = false;
	override function changeSelection(change:Int = 0)
	{
		super.changeSelection(change);

		var optionVar:String = @:privateAccess curOption.variable;

		switch(optionVar)
		{
			case 'noteSkin', 'splashSkin':
				if(!notesShown)
				{
					for (note in notes.members)
					{
						FlxTween.cancelTweensOf(note);
						FlxTween.tween(note, {y: noteY}, Math.abs(note.y / (200 + noteY)) / 3, {ease: FlxEase.quadInOut});
					}
				}
				notesShown = true;
				if (optionVar == 'splashSkin' && Math.abs(notes.members[0].y - noteY) < 25) playNoteSplashes();

			default:
				if(notesShown)
				{
					for (note in notes.members)
					{
						FlxTween.cancelTweensOf(note);
						FlxTween.tween(note, {y: -200}, Math.abs(note.y / (200 + noteY)) / 3, {ease: FlxEase.quadInOut});
					}
				}
				notesShown = false;
		}
	}

	function onChangeNoteSkin()
	{
		notes.forEachAlive(function(note:StrumNote) {
			changeNoteSkin(note);
			note.centerOffsets();
			note.centerOrigin();
		});
	}

	function changeNoteSkin(note:StrumNote)
	{
		note.texture = ClientPrefs.arrowSkinKey(false); //false: ignora la skin del chart para que la vista previa cambie
		note.playAnim('static');
	}

	function onChangeSplashSkin()
		playNoteSplashes();

	function playNoteSplashes()
	{
		splashes.forEach(function(splash:NoteSplash)
		{
			var hue:Float = ClientPrefs.arrowHSV[splash.ID][0] / 360;
			var sat:Float = ClientPrefs.arrowHSV[splash.ID][1] / 100;
			var brt:Float = ClientPrefs.arrowHSV[splash.ID][2] / 100;
			splash.revive();
			splash.setupNoteSplash(notes.members[splash.ID].x, notes.members[splash.ID].y, splash.ID, ClientPrefs.splashSkinKey(false), hue, sat, brt);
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
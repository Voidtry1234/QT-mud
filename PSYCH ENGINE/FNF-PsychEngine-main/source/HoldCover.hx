package;

import flixel.FlxG;
import flixel.FlxSprite;

class HoldCover extends FlxSprite
{
	public static var FOLDER:String = '';
	public static var LIBRARY:String = 'preload';
	public static var SCALE:Float = 1;
	public static var OFFSET_X:Float = 0;
	public static var OFFSET_Y:Float = 0;
	public static var OFFSET_Y_DOWNSCROLL:Float = 0;
	public static var ANCHOR_X:Float = 161;
	public static var ANCHOR_Y:Float = 151;
	public static var FPS:Int = 24;
	public static var MIN_TIME:Float = 0.15;

	public static var COLORS:Array<String> = ['Purple', 'Blue', 'Green', 'Red'];

	public var strum:StrumNote;
	public var noEnd:Bool = false;

	var available:Bool = true;
	var state:Int = 0;
	var holdTimer:Float = 0;
	var lastRatio:Float = -1;
	var endTime:Float = 0;
	var shownTime:Float = 0;

	public function new(strum:StrumNote, lane:Int)
	{
		super(0, 0);
		this.strum = strum;

		var color:String = COLORS[lane % 4];
		frames = Paths.getSparrowAtlas(FOLDER + 'holdCover' + color, LIBRARY);
		if(frames == null) available = false;

		if(available)
		{
			animation.addByPrefix('start', 'holdCoverStart' + color, FPS, false);
			animation.addByPrefix('hold', 'holdCover' + color, FPS, true);
			animation.addByPrefix('end', 'holdCoverEnd' + color, FPS, false);
		}

		antialiasing = ClientPrefs.globalAntialiasing;
		scrollFactor.set();
		moves = false;
		visible = false;
	}

	public function startHold(end:Float):Void
	{
		if(!available) return;
		endTime = end;
		shownTime = 0;
		show();
	}

	public function keepHold():Void
	{
		if(!available) return;
		holdTimer = 0;
		if(state == 0 && Conductor.songPosition < endTime - Conductor.stepCrochet) show();
	}

	public function endHold():Void
	{
		if(!available || state != 1) return;
		if(noEnd)
		{
			hide();
			return;
		}
		state = 2;
		animation.play('end', true);
		updatePosition();
	}

	function show():Void
	{
		holdTimer = 0;
		state = 1;
		visible = true;
		animation.play('start', true);
		updatePosition();
	}

	function hide():Void
	{
		state = 0;
		visible = false;
	}

	function updatePosition():Void
	{
		if(strum == null) return;

		var ratio:Float = (strum.width / Note.swagWidth) * SCALE;
		if(ratio != lastRatio)
		{
			lastRatio = ratio;
			scale.set(ratio, ratio);
			updateHitbox();
		}

		var extraY:Float = OFFSET_Y + (ClientPrefs.downScroll ? OFFSET_Y_DOWNSCROLL : 0);
		x = strum.x + strum.width / 2 - width / 2 - (ANCHOR_X - frameWidth / 2) * ratio + OFFSET_X * ratio;
		y = strum.y + strum.height / 2 - height / 2 - (ANCHOR_Y - frameHeight / 2) * ratio + extraY * ratio;
		alpha = strum.alpha;
	}

	override function update(elapsed:Float)
	{
		if(state == 1)
		{
			holdTimer += elapsed;
			if(animation.curAnim != null && animation.curAnim.name == 'start' && animation.curAnim.finished)
				animation.play('hold', true);

			shownTime += elapsed;

			if(Conductor.songPosition >= endTime)
			{
				if(shownTime >= MIN_TIME) endHold();
			}
			else if(holdTimer > Conductor.stepCrochet * 1.6 / 1000 && Conductor.songPosition < endTime - Conductor.stepCrochet * 1.6)
				hide();
		}
		else if(state == 2)
		{
			if(animation.curAnim == null || animation.curAnim.finished)
			{
				state = 0;
				visible = false;
			}
		}

		if(state != 0) updatePosition();
		super.update(elapsed);
	}
}

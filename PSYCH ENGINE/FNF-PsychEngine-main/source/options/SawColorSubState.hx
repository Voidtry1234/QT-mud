package options;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.graphics.FlxGraphic;
import flixel.input.keyboard.FlxKey;
import openfl.display.BitmapData;
import openfl.geom.Point;
import openfl.geom.Rectangle;
import openfl.geom.Matrix;
import openfl.geom.ColorTransform;
import openfl.display.BlendMode;
import openfl.events.Event;
import openfl.net.FileReference;
import openfl.net.FileFilter;

using StringTools;

//Options > Saw Colors
//Recolors every part of the saw separately. The saw is built piece by piece from the Animate spritemap (see SawAtlas),
//so every part is exact. Colors are saved in ClientPrefs.sawColors (part name => hex) and PlayState uses SawAtlas.buildFrames().
class SawColorSubState extends MusicBeatSubstate
{
	//---------------- Menu ----------------

	static inline var BOX_X:Int = 40;
	static inline var BOX_Y:Int = 100;
	static inline var BOX_W:Int = 1200;
	static inline var BOX_H:Int = 270;
	static inline var LIST_X:Int = 50;
	static inline var LIST_Y:Int = 410;
	static inline var ROW_H:Int = 25;
	static inline var WHEEL_X:Int = 400;
	static inline var WHEEL_Y:Int = 410;
	static inline var WHEEL_SIZE:Int = 210;
	static inline var SLIDER_X:Int = 628;
	static inline var SLIDER_Y:Int = 410;
	static inline var SLIDER_W:Int = 24;
	static inline var SLIDER_H:Int = 210;
	static inline var RIGHT_X:Int = 700;
	static inline var FRAME_TIME:Float = 1 / 24;
	static inline var HOLD_TIME:Float = 0.4;

	var mode:Int = 0; //0 Prepare, 1 Fire
	var cursor:Int = 0;
	var selected:Array<Int> = [];
	var table:Array<Int> = [];

	var hue:Float = 0;
	var sat:Float = 0.8;
	var bri:Float = 1;

	//Part list (10 rows max)
	var rowOuter:Array<FlxSprite> = [];
	var rowInner:Array<FlxSprite> = [];
	var rowSwatch:Array<FlxSprite> = [];
	var rowText:Array<FlxText> = [];
	var cursorText:FlxText;

	var tabPrepare:FlxText;
	var tabFire:FlxText;
	var tabLine:FlxSprite;

	var wheelCursor:FlxSprite;
	var sliderBmp:BitmapData;
	var sliderCursor:FlxSprite;
	var swatch:FlxSprite;
	var hexBox:FlxSprite;
	var hexText:FlxText;
	var resetSelText:FlxText;
	var resetAllText:FlxText;
	var selectionText:FlxText;
	var statusText:FlxText;
	var statusTimer:Float = 0;

	//Preview of the exported sheet (opens after CTRL+S)
	var previewing:Bool = false;
	var previewSheet:BitmapData;
	var previewItems:Array<FlxSprite> = [];
	var previewTexts:Array<FlxText> = [];
	var previewCanvas:Array<BitmapData> = [null, null];
	var previewCanvasSpr:Array<FlxSprite> = [null, null];
	var previewSheetBmp:BitmapData;
	var previewSheetSpr:FlxSprite;
	var previewInfo:FlxText;
	var previewView:Int = 0; //0 Fire, 1 Prepare, 2 whole sheet
	var previewFrame:Int = 0;
	var previewTimer:Float = 0;
	var dragX:Float = 0;
	var dragY:Float = 0;
	var previewTitle:FlxText;
	var previewSummary:FlxText;
	var previewOriginal:BitmapData;
	var originalOwned:Bool = false;
	var compareOn:Bool = false;
	var cmpDiff:Array<Array<Int>> = [];
	var cmpBad:Int = 0;
	var cmpWorst:Int = 0;
	var cmpWorstIndex:Int = 0;
	var saveRef:FileReference;
	var loadRef:FileReference;
	static inline var TOLERANCE:Int = 2;

	//Animated preview: [0] Prepare, [1] Fire
	var srcBmp:BitmapData;
	var pieces:Map<String, BitmapData> = new Map<String, BitmapData>();
	var animStart:Array<Int> = [SawAtlas.FIRE_COUNT, 0];
	var animCount:Array<Int> = [SawAtlas.PREPARE_COUNT, SawAtlas.FIRE_COUNT];
	var canvas:Array<BitmapData> = [null, null];
	var canvasSpr:Array<FlxSprite> = [null, null];
	var unionX:Array<Int> = [0, 0];
	var unionY:Array<Int> = [0, 0];
	var animFrame:Int = 0;
	var animTimer:Float = 0;

	var dragging:Int = 0; //0 none, 1 wheel, 2 brightness
	var editing:Bool = false;
	var editBuffer:String = '';
	var oldMouseVisible:Bool = false;
	var savedMuteKeys:Array<FlxKey>;
	var savedVolUpKeys:Array<FlxKey>;
	var savedVolDownKeys:Array<FlxKey>;

	public function new()
	{
		super();

		if(ClientPrefs.sawColors == null) ClientPrefs.sawColors = new Map<String, String>();
		table = SawAtlas.colorTable();

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('menuDesat'));
		bg.color = 0xFFea71fd;
		bg.screenCenter();
		bg.antialiasing = ClientPrefs.globalAntialiasing;
		addSpr(bg);

		addSpr(makeText(LIST_X, 24, "SAW COLORS", 40));

		//Prepare / Fire tabs
		tabPrepare = makeText(LIST_X + 330, 32, "PREPARE", 30);
		addSpr(tabPrepare);
		tabFire = makeText(LIST_X + 530, 32, "FIRE", 30);
		addSpr(tabFire);
		tabLine = new FlxSprite(LIST_X + 330, 68).makeGraphic(10, 3, FlxColor.WHITE, true);
		addSpr(tabLine);

		//Preview box
		var box:FlxSprite = new FlxSprite(BOX_X, BOX_Y).makeGraphic(BOX_W, BOX_H, FlxColor.BLACK, true);
		box.alpha = 0.55;
		addSpr(box);
		loadAnimations();

		//Part list
		addSpr(makeText(LIST_X, 380, "PARTS", 24));
		for (i in 0...10)
		{
			var y:Float = LIST_Y + i * ROW_H;
			var outer:FlxSprite = new FlxSprite(LIST_X + 14, y + 3).makeGraphic(18, 18, FlxColor.WHITE, true);
			var inner:FlxSprite = new FlxSprite(LIST_X + 17, y + 6).makeGraphic(12, 12, FlxColor.BLACK, true);
			var sw:FlxSprite = new FlxSprite(LIST_X + 40, y + 2).makeGraphic(20, 20, FlxColor.WHITE, true);
			var txt:FlxText = makeText(LIST_X + 70, y, "", 22);
			addSpr(outer);
			addSpr(inner);
			addSpr(sw);
			addSpr(txt);
			rowOuter.push(outer);
			rowInner.push(inner);
			rowSwatch.push(sw);
			rowText.push(txt);
		}
		cursorText = makeText(LIST_X - 12, LIST_Y, ">", 22);
		addSpr(cursorText);

		//Wheel (hue around, saturation towards the edge)
		var wheelBmp:BitmapData = new BitmapData(WHEEL_SIZE, WHEEL_SIZE, true, 0);
		var radius:Float = WHEEL_SIZE / 2;
		for (y in 0...WHEEL_SIZE)
		{
			for (x in 0...WHEEL_SIZE)
			{
				var dx:Float = x - radius + 0.5;
				var dy:Float = y - radius + 0.5;
				var dist:Float = Math.sqrt(dx * dx + dy * dy);
				if(dist > radius) continue;
				var h:Float = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
				wheelBmp.setPixel32(x, y, FlxColor.fromHSB(h, dist / radius, 1));
			}
		}
		var wheel:FlxSprite = new FlxSprite(WHEEL_X, WHEEL_Y).loadGraphic(FlxGraphic.fromBitmapData(wheelBmp, false, null, false));
		wheel.antialiasing = ClientPrefs.globalAntialiasing;
		addSpr(wheel);

		wheelCursor = new FlxSprite().makeGraphic(16, 16, FlxColor.BLACK, true);
		wheelCursor.pixels.fillRect(new Rectangle(3, 3, 10, 10), FlxColor.WHITE);
		addSpr(wheelCursor);

		//Brightness bar
		addSpr(new FlxSprite(SLIDER_X - 3, SLIDER_Y - 3).makeGraphic(SLIDER_W + 6, SLIDER_H + 6, FlxColor.WHITE, true));
		sliderBmp = new BitmapData(SLIDER_W, SLIDER_H, true, 0xFF000000);
		addSpr(new FlxSprite(SLIDER_X, SLIDER_Y).loadGraphic(FlxGraphic.fromBitmapData(sliderBmp, false, null, false)));
		sliderCursor = new FlxSprite(SLIDER_X - 8).makeGraphic(SLIDER_W + 16, 8, FlxColor.WHITE, true);
		sliderCursor.pixels.fillRect(new Rectangle(2, 2, SLIDER_W + 12, 4), FlxColor.BLACK);
		addSpr(sliderCursor);

		//Color + hex
		addSpr(makeText(RIGHT_X, 420, "HEX", 26));
		swatch = new FlxSprite(RIGHT_X + 66, 414).makeGraphic(38, 38, FlxColor.WHITE, true);
		addSpr(swatch);
		hexBox = new FlxSprite(RIGHT_X + 116, 410).makeGraphic(220, 46, 0xFF2A2A2A, true);
		addSpr(hexBox);
		hexText = makeText(RIGHT_X + 128, 417, "", 30);
		addSpr(hexText);

		resetSelText = makeText(RIGHT_X, 478, "RESET PARTS  (R)", 24);
		addSpr(resetSelText);
		resetAllText = makeText(RIGHT_X, 514, "RESET ALL  (CTRL+R)", 24);
		addSpr(resetAllText);

		selectionText = new FlxText(RIGHT_X, 560, 540, "", 20);
		selectionText.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		addSpr(selectionText);

		statusText = new FlxText(RIGHT_X, 610, 540, "", 18);
		statusText.setFormat(Paths.font("vcr.ttf"), 18, 0xFFB6FFB6, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		addSpr(statusText);

		var hint:FlxText = makeText(LIST_X, FlxG.height - 46, "UP/DOWN: part   CTRL+CLICK or CTRL+ARROWS and SPACE: select several   CTRL+A: all   TAB: Prepare/Fire\nLEFT/RIGHT: hue   SHIFT+UP/DOWN: brightness   ENTER: type hex   CTRL+S: export attackv6.png   ESC: save and exit", 16);
		hint.alpha = 0.8;
		addSpr(hint);

		oldMouseVisible = FlxG.mouse.visible;
		FlxG.mouse.visible = true;

		setMode(0);
	}

	function makeText(x:Float, y:Float, text:String, size:Int):FlxText
	{
		var txt:FlxText = new FlxText(x, y, 0, text, size);
		txt.setFormat(Paths.font("vcr.ttf"), size, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		return txt;
	}

	function addSpr(spr:FlxSprite):Void
	{
		spr.scrollFactor.set();
		add(spr);
	}

	//Builds a canvas big enough for the whole Prepare / Fire animation
	function loadAnimations():Void
	{
		try
		{
			srcBmp = SawAtlas.loadSpritemap();
			if(srcBmp == null) return;
			pieces = SawAtlas.makePieces(srcBmp, table);

			for (m in 0...2)
			{
				var minX:Int = 99999;
				var minY:Int = 99999;
				var maxX:Int = -99999;
				var maxY:Int = -99999;
				for (k in 0...animCount[m])
				{
					var r:Array<Int> = SawAtlas.frameRect(animStart[m] + k);
					if(r[4] < minX) minX = r[4];
					if(r[5] < minY) minY = r[5];
					if(r[4] + r[2] > maxX) maxX = r[4] + r[2];
					if(r[5] + r[3] > maxY) maxY = r[5] + r[3];
				}
				unionX[m] = minX;
				unionY[m] = minY;
				var w:Int = maxX - minX;
				var h:Int = maxY - minY;

				canvas[m] = new BitmapData(w, h, true, 0);
				var spr:FlxSprite = new FlxSprite().loadGraphic(FlxGraphic.fromBitmapData(canvas[m], false, null, false));
				var scale:Float = Math.min((BOX_W - 30) / w, (BOX_H - 30) / h);
				spr.setGraphicSize(Std.int(w * scale));
				spr.updateHitbox();
				spr.x = BOX_X + (BOX_W - spr.width) / 2;
				spr.y = BOX_Y + (BOX_H - spr.height) / 2;
				spr.antialiasing = ClientPrefs.globalAntialiasing;
				addSpr(spr);
				canvasSpr[m] = spr;
			}
		}
		catch(e:Dynamic)
		{
			trace('Saw colors preview error: ' + e);
		}
	}

	//Draws the current animation frame (with the current colors) into the canvas
	function drawFrame():Void
	{
		var cv:BitmapData = canvas[mode];
		if(cv == null || srcBmp == null) return;
		if(animFrame >= animCount[mode]) animFrame = 0;

		var index:Int = animStart[mode] + animFrame;
		var r:Array<Int> = SawAtlas.frameRect(index);
		cv.fillRect(cv.rect, 0);
		try
		{
			SawAtlas.drawFrame(index, cv, r[4] - unionX[mode], r[5] - unionY[mode], pieces);
		}
		catch(e:Dynamic) {}
	}

	//Recolors the pieces after a color change
	function rebuildPieces():Void
	{
		if(srcBmp == null) return;
		for (bmp in pieces) bmp.dispose();
		pieces = SawAtlas.makePieces(srcBmp, table);
	}

	//Loops the whole animation of the current tab
	function updateAnimation(elapsed:Float):Void
	{
		var count:Int = animCount[mode];
		if(count == 0) return;
		animTimer += elapsed;
		var changed:Bool = false;
		while(true)
		{
			var wait:Float = (animFrame >= count - 1) ? HOLD_TIME : FRAME_TIME;
			if(animTimer < wait) break;
			animTimer -= wait;
			animFrame++;
			if(animFrame >= count) animFrame = 0;
			changed = true;
		}
		if(changed) drawFrame();
	}

	function listParts():Array<Int>
	{
		return (mode == 0) ? SawAtlas.PREPARE_PARTS : SawAtlas.FIRE_PARTS;
	}

	function partHex(id:Int):String
	{
		var name:String = SawAtlas.PART_NAMES[id];
		if(!ClientPrefs.sawColors.exists(name)) return '';
		var hex:String = ClientPrefs.sawColors.get(name);
		if(SawAtlas.hexToRGB(hex) < 0) return '';
		return hex;
	}

	//Moves the wheel to the part's color (if it has one)
	function loadWheelFrom(id:Int):Void
	{
		var rgb:Int = SawAtlas.hexToRGB(partHex(id));
		if(rgb < 0) return;
		var c:FlxColor = FlxColor.fromInt(0xFF000000 | rgb);
		hue = c.hue;
		sat = c.saturation;
		bri = c.brightness;
	}

	function setMode(newMode:Int):Void
	{
		mode = newMode;
		var list:Array<Int> = listParts();
		if(cursor >= list.length) cursor = list.length - 1;
		if(cursor < 0) cursor = 0;

		//Drop selected parts that don't exist in this tab
		var keep:Array<Int> = [];
		for (id in selected) if(list.indexOf(id) >= 0) keep.push(id);
		selected = keep;
		if(selected.length == 0) selected.push(list[cursor]);
		else cursor = list.indexOf(selected[0]);
		loadWheelFrom(selected[0]);

		for (i in 0...canvasSpr.length)
			if(canvasSpr[i] != null) canvasSpr[i].visible = (i == mode);

		var active:FlxText = (mode == 0) ? tabPrepare : tabFire;
		tabPrepare.alpha = (mode == 0) ? 1 : 0.4;
		tabFire.alpha = (mode == 1) ? 1 : 0.4;
		tabLine.x = active.x;
		tabLine.setGraphicSize(Std.int(active.width), 3);
		tabLine.updateHitbox();

		animFrame = 0;
		animTimer = 0;
		refresh();
	}

	function selectOnly(index:Int):Void
	{
		var list:Array<Int> = listParts();
		cursor = index;
		selected = [list[index]];
		loadWheelFrom(list[index]);
		refresh();
	}

	function toggleSelect(index:Int):Void
	{
		var list:Array<Int> = listParts();
		var id:Int = list[index];
		cursor = index;
		if(selected.indexOf(id) >= 0)
		{
			if(selected.length > 1) selected.remove(id);
		}
		else
		{
			selected.push(id);
			loadWheelFrom(id);
		}
		refresh();
	}

	function selectAll():Void
	{
		selected = listParts().copy();
		refresh();
	}

	function moveCursor(change:Int, keepSelection:Bool):Void
	{
		var list:Array<Int> = listParts();
		var next:Int = cursor + change;
		if(next < 0) next = list.length - 1;
		if(next >= list.length) next = 0;
		FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);
		if(keepSelection)
		{
			cursor = next;
			refresh();
		}
		else selectOnly(next);
	}

	//Wheel / brightness / hue changed: applies to every selected part
	function colorChanged():Void
	{
		var hex:String = AlertColorSubState.toHex(FlxColor.fromHSB(hue, sat, bri));
		for (id in selected) ClientPrefs.sawColors.set(SawAtlas.PART_NAMES[id], hex);
		refresh();
	}

	function resetSelected():Void
	{
		for (id in selected) ClientPrefs.sawColors.remove(SawAtlas.PART_NAMES[id]);
		FlxG.sound.play(Paths.sound('cancelMenu'), 0.5);
		refresh();
	}

	function resetAll():Void
	{
		ClientPrefs.sawColors = new Map<String, String>();
		FlxG.sound.play(Paths.sound('cancelMenu'), 0.5);
		refresh();
	}

	function refresh():Void
	{
		var list:Array<Int> = listParts();
		table = SawAtlas.colorTable();
		rebuildPieces();

		//List
		for (i in 0...rowText.length)
		{
			var show:Bool = i < list.length;
			rowOuter[i].visible = show;
			rowSwatch[i].visible = show;
			rowText[i].visible = show;
			rowInner[i].visible = show;
			if(!show) continue;

			var id:Int = list[i];
			var isSel:Bool = selected.indexOf(id) >= 0;
			rowInner[i].visible = !isSel; //Filled white box = selected
			rowText[i].text = SawAtlas.PART_NAMES[id];
			rowText[i].alpha = isSel ? 1 : 0.6;
			var rgb:Int = SawAtlas.hexToRGB(partHex(id));
			rowSwatch[i].color = (rgb >= 0) ? (0xFF000000 | rgb) : 0xFF777777;
			rowSwatch[i].alpha = (rgb >= 0) ? 1 : 0.5;
		}
		cursorText.y = LIST_Y + cursor * ROW_H;

		//Wheel and brightness
		var radius:Float = WHEEL_SIZE / 2;
		var ang:Float = hue * Math.PI / 180;
		wheelCursor.x = WHEEL_X + radius + Math.cos(ang) * sat * radius - wheelCursor.width / 2;
		wheelCursor.y = WHEEL_Y + radius + Math.sin(ang) * sat * radius - wheelCursor.height / 2;
		for (y in 0...SLIDER_H)
			sliderBmp.fillRect(new Rectangle(0, y, SLIDER_W, 1), FlxColor.fromHSB(hue, sat, 1 - (y / (SLIDER_H - 1))));
		sliderCursor.y = SLIDER_Y + (1 - bri) * SLIDER_H - sliderCursor.height / 2;

		//Hex of the selection
		var firstHex:String = partHex(selected[0]);
		var mixed:Bool = false;
		for (id in selected) if(partHex(id) != firstHex) mixed = true;
		if(mixed)
		{
			hexText.text = "MIXED";
			swatch.color = 0xFF777777;
		}
		else if(firstHex == '')
		{
			hexText.text = "ORIGINAL";
			swatch.color = 0xFF777777;
		}
		else
		{
			hexText.text = firstHex;
			swatch.color = 0xFF000000 | SawAtlas.hexToRGB(firstHex);
		}

		var names:Array<String> = [];
		for (id in selected) names.push(SawAtlas.PART_NAMES[id]);
		selectionText.text = "SELECTED: " + names.join(', ');

		drawFrame();
	}

	function inRect(spr:FlxSprite, mx:Float, my:Float):Bool
	{
		return mx >= spr.x && mx <= spr.x + spr.width && my >= spr.y && my <= spr.y + spr.height;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if(previewing)
		{
			updatePreview(elapsed);
			return;
		}

		updateAnimation(elapsed);

		if(statusTimer > 0)
		{
			statusTimer -= elapsed;
			if(statusTimer <= 0) statusText.text = '';
		}

		if(editing)
		{
			updateEditing();
			return;
		}

		var ctrl:Bool = FlxG.keys.pressed.CONTROL;
		var shift:Bool = FlxG.keys.pressed.SHIFT;
		var list:Array<Int> = listParts();

		//---- Mouse ----
		var mx:Float = FlxG.mouse.screenX;
		var my:Float = FlxG.mouse.screenY;
		var radius:Float = WHEEL_SIZE / 2;
		var dx:Float = mx - (WHEEL_X + radius);
		var dy:Float = my - (WHEEL_Y + radius);

		if(FlxG.mouse.justPressed)
		{
			if(Math.sqrt(dx * dx + dy * dy) <= radius) dragging = 1;
			else if(mx >= SLIDER_X - 8 && mx <= SLIDER_X + SLIDER_W + 8 && my >= SLIDER_Y && my <= SLIDER_Y + SLIDER_H) dragging = 2;
			else if(inRect(hexBox, mx, my)) startEditing();
			else if(inRect(resetSelText, mx, my)) resetSelected();
			else if(inRect(resetAllText, mx, my)) resetAll();
			else if(inRect(tabPrepare, mx, my)) { if(mode != 0) setMode(0); }
			else if(inRect(tabFire, mx, my)) { if(mode != 1) setMode(1); }
			else if(mx >= LIST_X - 20 && mx <= LIST_X + 300 && my >= LIST_Y)
			{
				var index:Int = Std.int((my - LIST_Y) / ROW_H);
				if(index >= 0 && index < list.length)
				{
					if(ctrl) toggleSelect(index);
					else selectOnly(index);
				}
			}
		}
		if(!FlxG.mouse.pressed) dragging = 0;

		if(dragging == 1)
		{
			sat = Math.min(1, Math.sqrt(dx * dx + dy * dy) / radius);
			hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
			colorChanged();
		}
		else if(dragging == 2)
		{
			bri = 1 - Math.max(0, Math.min(1, (my - SLIDER_Y) / SLIDER_H));
			colorChanged();
		}

		//---- Keyboard ----
		var changed:Bool = false;
		if(shift)
		{
			if(FlxG.keys.pressed.UP) { bri = Math.min(1, bri + 0.6 * elapsed); changed = true; }
			if(FlxG.keys.pressed.DOWN) { bri = Math.max(0, bri - 0.6 * elapsed); changed = true; }
		}
		else
		{
			if(FlxG.keys.justPressed.UP) moveCursor(-1, ctrl);
			if(FlxG.keys.justPressed.DOWN) moveCursor(1, ctrl);
		}
		if(FlxG.keys.pressed.LEFT) { hue = (hue - 90 * elapsed + 360) % 360; changed = true; }
		if(FlxG.keys.pressed.RIGHT) { hue = (hue + 90 * elapsed) % 360; changed = true; }
		if(changed) colorChanged();

		if(ctrl && FlxG.keys.justPressed.S) exportSheet();
		else if(FlxG.keys.justPressed.SPACE) toggleSelect(cursor);
		else if(ctrl && FlxG.keys.justPressed.A) selectAll();
		else if(FlxG.keys.justPressed.TAB) setMode(mode == 0 ? 1 : 0);
		else if(FlxG.keys.justPressed.ENTER) startEditing();
		else if(FlxG.keys.justPressed.R)
		{
			if(ctrl) resetAll();
			else resetSelected();
		}
		else if(FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.BACKSPACE) exitMenu();
	}

	//CTRL+S: builds attackv6.png (laid out like the universal attackv6.xml), asks where to save it and compares it with the original
	function exportSheet():Void
	{
		var sheet:BitmapData = SawAtlas.exportSheet(SawAtlas.colorTable());
		if(sheet == null)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'), 0.5);
			statusText.color = 0xFFFF8080;
			statusText.text = "COULD NOT BUILD THE SHEET (is spritemap1.png missing?)";
			statusTimer = 5;
			return;
		}
		openPreview(sheet);
		saveDialog();
	}

	//Save window of the computer: choose any folder
	function saveDialog():Void
	{
		if(previewSheet == null) return;
		try
		{
			var bytes:openfl.utils.ByteArray = SawAtlas.encodePng(previewSheet);
			saveRef = new FileReference();
			saveRef.addEventListener(Event.SELECT, onSaveSelected);
			saveRef.addEventListener(Event.CANCEL, onSaveCancelled);
			saveRef.save(bytes, SawAtlas.EXPORT_NAME + '.png');
		}
		catch(e:Dynamic)
		{
			previewTitle.color = 0xFFFF8080;
			previewTitle.text = "COULD NOT OPEN THE SAVE WINDOW (CTRL+S to try again)";
		}
	}

	function onSaveSelected(_:Event):Void
	{
		if(!previewing) return;
		FlxG.sound.play(Paths.sound('confirmMenu'), 0.5);
		previewTitle.color = 0xFFB6FFB6;
		previewTitle.text = "SAVED: " + saveRef.name + "   (CTRL+S: save again)";
	}

	function onSaveCancelled(_:Event):Void
	{
		if(!previewing) return;
		previewTitle.color = 0xFFFFE070;
		previewTitle.text = "NOT SAVED YET - CTRL+S to choose where to save attackv6.png";
	}

	function addPreview(spr:FlxSprite):FlxSprite
	{
		addSpr(spr);
		previewItems.push(spr);
		return spr;
	}

	function addPreviewText(x:Float, y:Float, text:String, size:Int, ?color:Int = 0xFFFFFFFF):FlxText
	{
		var txt:FlxText = makeText(x, y, text, size);
		txt.color = color;
		addSpr(txt);
		previewTexts.push(txt);
		return txt;
	}

	//Shows the sheet the way the game will use it: every frame cut with the universal xml and put at its frameX / frameY,
	//and compared with the original attackv6.png
	function openPreview(sheet:BitmapData):Void
	{
		closePreview();
		previewSheet = sheet;
		previewing = true;
		var UNI:Array<Int> = SawAtlas.UNI;

		addPreview(new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFA0A0A0A, true));

		for (m in 0...2)
		{
			var u:Int = (m == 0 ? 0 : SawAtlas.UNI_FIRE) * 8;
			var fw:Int = UNI[u + 6];
			var fh:Int = UNI[u + 7];
			previewCanvas[m] = new BitmapData(fw, fh, true, 0xFF303030);
			var spr:FlxSprite = new FlxSprite().loadGraphic(FlxGraphic.fromBitmapData(previewCanvas[m], false, null, false));
			var scale:Float = Math.min(1200 / fw, 520 / fh);
			spr.setGraphicSize(Std.int(fw * scale));
			spr.updateHitbox();
			spr.x = (FlxG.width - spr.width) / 2;
			spr.y = 110;
			spr.antialiasing = true;
			previewCanvasSpr[m] = spr;
			addPreview(spr);
		}

		previewSheetBmp = new BitmapData(SawAtlas.UNI_SHEET_W, SawAtlas.UNI_SHEET_H, true, 0xFF303030);
		previewSheetSpr = new FlxSprite().loadGraphic(FlxGraphic.fromBitmapData(previewSheetBmp, false, null, false));
		var s0:Float = (FlxG.height - 120) / SawAtlas.UNI_SHEET_H;
		previewSheetSpr.scale.set(s0, s0);
		previewSheetSpr.updateHitbox();
		previewSheetSpr.x = (FlxG.width - previewSheetSpr.width) / 2;
		previewSheetSpr.y = 100;
		previewSheetSpr.antialiasing = true;
		addPreview(previewSheetSpr);

		addPreview(new FlxSprite().makeGraphic(FlxG.width, 96, 0xFF0A0A0A, true));
		addPreview(new FlxSprite(0, FlxG.height - 30).makeGraphic(FlxG.width, 30, 0xFF0A0A0A, true));

		previewTitle = addPreviewText(20, 8, "", 22);
		previewInfo = addPreviewText(20, 38, "", 26);
		previewSummary = addPreviewText(20, 70, "", 16, 0xFFCCCCCC);
		addPreviewText(20, FlxG.height - 26, "TAB / LEFT / RIGHT: Fire - Prepare - Sheet   C: compare on/off   L: load original   CTRL+S: save   WHEEL + DRAG: zoom / move   ENTER / ESC: close", 14, 0xFFCCCCCC);

		previewTitle.color = 0xFFFFE070;
		previewTitle.text = "attackv6.png built - choose where to save it (CTRL+S to open the window again)";

		//Original attackv6.png (from the mod, or ask for it with L)
		var original:BitmapData = SawAtlas.loadOriginal();
		if(original != null) setOriginal(original, false);
		setPreviewView(0);
	}

	function setOriginal(bmp:BitmapData, owned:Bool):Void
	{
		if(previewOriginal != null && originalOwned) previewOriginal.dispose();
		previewOriginal = bmp;
		originalOwned = owned;
		compareOn = true;
		computeCompare();
	}

	//Compares the place of the visible pixels of every frame (original vs new), inside the cell of the xml
	function computeCompare():Void
	{
		var UNI:Array<Int> = SawAtlas.UNI;
		cmpDiff = [];
		cmpBad = 0;
		cmpWorst = 0;
		cmpWorstIndex = 0;
		var zero:openfl.geom.Point = new openfl.geom.Point(0, 0);
		for (i in 0...SawAtlas.UNI_COUNT)
		{
			var u:Int = i * 8;
			var w:Int = UNI[u + 2];
			var h:Int = UNI[u + 3];
			var cell:Rectangle = new Rectangle(UNI[u], UNI[u + 1], w, h);
			var a:BitmapData = new BitmapData(w, h, true, 0);
			var b:BitmapData = new BitmapData(w, h, true, 0);
			a.copyPixels(previewOriginal, cell, zero);
			b.copyPixels(previewSheet, cell, zero);
			var ra:Rectangle = a.getColorBoundsRect(0xFF000000, 0x00000000, false);
			var rb:Rectangle = b.getColorBoundsRect(0xFF000000, 0x00000000, false);
			a.dispose();
			b.dispose();
			var d:Array<Int> = [Std.int(rb.x - ra.x), Std.int(rb.y - ra.y), Std.int(rb.right - ra.right), Std.int(rb.bottom - ra.bottom)];
			cmpDiff.push(d);
			var worst:Int = 0;
			for (v in d) if(Math.abs(v) > worst) worst = Std.int(Math.abs(v));
			if(worst > TOLERANCE) cmpBad++;
			if(worst > cmpWorst)
			{
				cmpWorst = worst;
				cmpWorstIndex = i;
			}
		}
	}

	function frameLabel(index:Int):String
	{
		return (index < SawAtlas.UNI_FIRE) ? "FIRE " + (index + 1) : "PREPARE " + (index - SawAtlas.UNI_FIRE + 1);
	}

	function updateSummary():Void
	{
		if(previewOriginal == null)
		{
			previewSummary.color = 0xFFFFE070;
			previewSummary.text = "Original attackv6.png not found: press L and choose it to compare the positions.";
		}
		else if(!compareOn)
		{
			previewSummary.color = 0xFFCCCCCC;
			previewSummary.text = "Blue box = cell of the universal attackv6.xml. Press C to compare with the original.";
		}
		else
		{
			var ok:Int = SawAtlas.UNI_COUNT - cmpBad;
			previewSummary.color = (cmpBad == 0) ? 0xFFB6FFB6 : 0xFFFF8080;
			previewSummary.text = "RED = original   CYAN = new   WHITE = same place.   " + ok + " / " + SawAtlas.UNI_COUNT + " frames match (max " + TOLERANCE + " px)"
				+ ((cmpBad == 0) ? "" : ". Worst: " + frameLabel(cmpWorstIndex) + ", " + cmpWorst + " px");
		}
	}

	function outline(bmp:BitmapData, x:Int, y:Int, w:Int, h:Int, t:Int, color:Int):Void
	{
		bmp.fillRect(new Rectangle(x, y, w, t), color);
		bmp.fillRect(new Rectangle(x, y + h - t, w, t), color);
		bmp.fillRect(new Rectangle(x, y, t, h), color);
		bmp.fillRect(new Rectangle(x + w - t, y, t, h), color);
	}

	function comparing():Bool
	{
		return compareOn && previewOriginal != null;
	}

	//Whole sheet (new, or original + new overlapped), with the xml boxes in blue
	function drawSheetView():Void
	{
		var UNI:Array<Int> = SawAtlas.UNI;
		var bmp:BitmapData = previewSheetBmp;
		if(comparing())
		{
			bmp.fillRect(bmp.rect, 0xFF101010);
			bmp.draw(previewOriginal, null, new ColorTransform(0, 0, 0, 0.75, 255, 50, 50, 0), BlendMode.ADD);
			bmp.draw(previewSheet, null, new ColorTransform(0, 0, 0, 0.75, 0, 220, 255, 0), BlendMode.ADD);
		}
		else
		{
			bmp.fillRect(bmp.rect, 0xFF303030);
			bmp.copyPixels(previewSheet, previewSheet.rect, new openfl.geom.Point(0, 0), null, null, true);
		}
		for (i in 0...SawAtlas.UNI_COUNT)
			outline(bmp, UNI[i * 8], UNI[i * 8 + 1], UNI[i * 8 + 2], UNI[i * 8 + 3], 2, 0xFF00C8FF);
	}

	function setPreviewView(v:Int):Void
	{
		previewView = v;
		previewFrame = 0;
		previewTimer = 0;
		for (m in 0...2) previewCanvasSpr[m].visible = (v == m);
		previewSheetSpr.visible = (v == 2);
		updateSummary();
		if(v < 2) drawPreviewFrame();
		else
		{
			previewInfo.color = 0xFFFFFFFF;
			previewInfo.text = "WHOLE SHEET";
			drawSheetView();
		}
	}

	function refreshPreview():Void
	{
		updateSummary();
		if(previewView < 2) drawPreviewFrame();
		else drawSheetView();
	}

	//Draws the current frame like the game does: cut the cell out of the png and put it at frameX / frameY of its original frame
	function drawPreviewFrame():Void
	{
		var UNI:Array<Int> = SawAtlas.UNI;
		var m:Int = previewView;
		var cv:BitmapData = previewCanvas[m];
		var index:Int = (m == 0 ? 0 : SawAtlas.UNI_FIRE) + previewFrame;
		var u:Int = index * 8;
		var px:Int = -UNI[u + 4];
		var py:Int = -UNI[u + 5];
		var w:Int = UNI[u + 2];
		var h:Int = UNI[u + 3];
		var cmp:Bool = comparing();

		cv.fillRect(cv.rect, cmp ? 0xFF101010 : 0xFF303030);
		if(cmp)
		{
			var clip:Rectangle = new Rectangle(px, py, w, h);
			var mat:Matrix = new Matrix(1, 0, 0, 1, px - UNI[u], py - UNI[u + 1]);
			cv.draw(previewOriginal, mat, new ColorTransform(0, 0, 0, 0.75, 255, 50, 50, 0), BlendMode.ADD, clip);
			cv.draw(previewSheet, mat, new ColorTransform(0, 0, 0, 0.75, 0, 220, 255, 0), BlendMode.ADD, clip);
		}
		else cv.copyPixels(previewSheet, new Rectangle(UNI[u], UNI[u + 1], w, h), new openfl.geom.Point(px, py), null, null, true);
		outline(cv, px, py, w, h, 4, 0xFF00C8FF);
		outline(cv, 0, 0, UNI[u + 6], UNI[u + 7], 6, 0xFFFFFFFF);

		var info:String = frameLabel(index) + " / " + (m == 0 ? SawAtlas.UNI_FIRE : SawAtlas.UNI_PREPARE);
		previewInfo.color = 0xFFFFFFFF;
		if(cmp)
		{
			var d:Array<Int> = cmpDiff[index];
			var worst:Int = 0;
			for (v in d) if(Math.abs(v) > worst) worst = Std.int(Math.abs(v));
			info = frameLabel(index) + "   left " + d[0] + "  top " + d[1] + "  right " + d[2] + "  bottom " + d[3] + " px";
			previewInfo.color = (worst > TOLERANCE) ? 0xFFFF8080 : 0xFFB6FFB6;
		}
		previewInfo.text = info;
	}

	function loadOriginalDialog():Void
	{
		try
		{
			loadRef = new FileReference();
			loadRef.addEventListener(Event.SELECT, function(_:Event) { loadRef.load(); });
			loadRef.addEventListener(Event.COMPLETE, function(_:Event)
			{
				if(!previewing) return;
				try
				{
					var bmp:BitmapData = BitmapData.fromBytes(loadRef.data);
					if(bmp == null || bmp.width != SawAtlas.UNI_SHEET_W || bmp.height != SawAtlas.UNI_SHEET_H)
					{
						previewSummary.color = 0xFFFF8080;
						previewSummary.text = "That image is not 4096x4096: choose the original attackv6.png.";
						return;
					}
					setOriginal(bmp, true);
					refreshPreview();
				}
				catch(e:Dynamic)
				{
					previewSummary.color = 0xFFFF8080;
					previewSummary.text = "Could not read that image.";
				}
			});
			loadRef.browse([new FileFilter('PNG image', '*.png')]);
		}
		catch(e:Dynamic) {}
	}

	function updatePreview(elapsed:Float):Void
	{
		var ctrl:Bool = FlxG.keys.pressed.CONTROL;
		if(ctrl && FlxG.keys.justPressed.S)
		{
			saveDialog();
			return;
		}
		if(FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.ENTER)
		{
			closePreview();
			return;
		}
		if(FlxG.keys.justPressed.TAB || FlxG.keys.justPressed.RIGHT) setPreviewView((previewView + 1) % 3);
		else if(FlxG.keys.justPressed.LEFT) setPreviewView((previewView + 2) % 3);
		else if(FlxG.keys.justPressed.C && previewOriginal != null)
		{
			compareOn = !compareOn;
			refreshPreview();
		}
		else if(FlxG.keys.justPressed.L) loadOriginalDialog();

		if(previewView == 2)
		{
			var spr:FlxSprite = previewSheetSpr;
			var mx:Float = FlxG.mouse.screenX;
			var my:Float = FlxG.mouse.screenY;
			if(FlxG.mouse.wheel != 0)
			{
				var oldScale:Float = spr.scale.x;
				var newScale:Float = Math.max(0.1, Math.min(2, oldScale * Math.pow(1.2, FlxG.mouse.wheel)));
				spr.scale.set(newScale, newScale);
				spr.updateHitbox();
				spr.x = mx - (mx - spr.x) * (newScale / oldScale);
				spr.y = my - (my - spr.y) * (newScale / oldScale);
			}
			if(FlxG.mouse.justPressed)
			{
				dragX = mx;
				dragY = my;
			}
			else if(FlxG.mouse.pressed)
			{
				spr.x += mx - dragX;
				spr.y += my - dragY;
				dragX = mx;
				dragY = my;
			}
		}
		else
		{
			var count:Int = (previewView == 0) ? SawAtlas.UNI_FIRE : SawAtlas.UNI_PREPARE;
			previewTimer += elapsed;
			var changed:Bool = false;
			while(true)
			{
				var wait:Float = (previewFrame >= count - 1) ? HOLD_TIME : FRAME_TIME;
				if(previewTimer < wait) break;
				previewTimer -= wait;
				previewFrame++;
				if(previewFrame >= count) previewFrame = 0;
				changed = true;
			}
			if(changed) drawPreviewFrame();
		}
	}

	function closePreview():Void
	{
		previewing = false;
		for (spr in previewItems)
		{
			remove(spr, true);
			spr.destroy();
		}
		for (txt in previewTexts)
		{
			remove(txt, true);
			txt.destroy();
		}
		previewItems = [];
		previewTexts = [];
		for (m in 0...2)
		{
			if(previewCanvas[m] != null) previewCanvas[m].dispose();
			previewCanvas[m] = null;
			previewCanvasSpr[m] = null;
		}
		if(previewSheetBmp != null) previewSheetBmp.dispose();
		if(previewSheet != null) previewSheet.dispose();
		if(previewOriginal != null && originalOwned) previewOriginal.dispose();
		previewSheetBmp = null;
		previewSheet = null;
		previewOriginal = null;
		originalOwned = false;
		compareOn = false;
		previewSheetSpr = null;
	}

	//---- Typing a hex code ----
	function startEditing():Void
	{
		editing = true;
		editBuffer = '';
		//Disable the volume keys while typing (0, + and - change the volume)
		savedMuteKeys = FlxG.sound.muteKeys;
		savedVolUpKeys = FlxG.sound.volumeUpKeys;
		savedVolDownKeys = FlxG.sound.volumeDownKeys;
		FlxG.sound.muteKeys = [];
		FlxG.sound.volumeUpKeys = [];
		FlxG.sound.volumeDownKeys = [];
		hexBox.color = 0xFFB44DFF;
		hexText.text = '#_';
	}

	function stopEditing():Void
	{
		editing = false;
		FlxG.sound.muteKeys = savedMuteKeys;
		FlxG.sound.volumeUpKeys = savedVolUpKeys;
		FlxG.sound.volumeDownKeys = savedVolDownKeys;
		hexBox.color = FlxColor.WHITE;
		refresh();
	}

	function updateEditing():Void
	{
		var key:Int = FlxG.keys.firstJustPressed();
		if(key == -1) return;

		if(key == 13) //ENTER
		{
			var rgb:Int = SawAtlas.hexToRGB(editBuffer);
			if(rgb >= 0)
			{
				var c:FlxColor = FlxColor.fromInt(0xFF000000 | rgb);
				hue = c.hue;
				sat = c.saturation;
				bri = c.brightness;
				var hex:String = AlertColorSubState.toHex(c);
				for (id in selected) ClientPrefs.sawColors.set(SawAtlas.PART_NAMES[id], hex);
				FlxG.sound.play(Paths.sound('confirmMenu'), 0.5);
			}
			stopEditing();
			return;
		}
		if(key == 27) //ESC: cancel
		{
			stopEditing();
			return;
		}

		if(key == 8) //BACKSPACE
		{
			if(editBuffer.length > 0) editBuffer = editBuffer.substr(0, editBuffer.length - 1);
		}
		else if(editBuffer.length < 6)
		{
			var ch:String = '';
			if(key >= 48 && key <= 57) ch = String.fromCharCode(key);			//0-9
			else if(key >= 96 && key <= 105) ch = String.fromCharCode(key - 48);	//Numpad 0-9
			else if(key >= 65 && key <= 70) ch = String.fromCharCode(key);		//A-F
			editBuffer += ch;
		}
		hexText.text = '#' + editBuffer + '_';
	}

	function exitMenu():Void
	{
		if(editing) stopEditing();
		if(previewing) closePreview();
		ClientPrefs.saveSettings();
		FlxG.mouse.visible = oldMouseVisible;
		FlxG.sound.play(Paths.sound('cancelMenu'), 0.6);
		close();
	}
}

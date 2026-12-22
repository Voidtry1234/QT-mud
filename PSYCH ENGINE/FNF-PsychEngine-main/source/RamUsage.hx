package;

import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.events.Event;
import openfl.system.System;

/**
 * Contador de RAM en pantalla (Options > Graphics > Show RAM Usage).
 * En Windows lee la memoria REAL del proceso (working set), la misma que ve el Administrador de tareas
 * (puede diferir unos MB). En otras plataformas usa la memoria del heap de Haxe.
 */
#if (windows && cpp)
@:cppFileCode('
#define PSAPI_VERSION 2
#include <windows.h>
#include <psapi.h>
static double ramUsageWorkingSet()
{
	PROCESS_MEMORY_COUNTERS pmc;
	if (GetProcessMemoryInfo(GetCurrentProcess(), &pmc, sizeof(pmc))) return (double)pmc.WorkingSetSize;
	return 0;
}
')
#end
class RamUsage extends TextField
{
	var elapsedMs:Float = 0;
	var lastTime:Int = 0;

	public function new(x:Float = 10, y:Float = 22, color:Int = 0xFFFFFF)
	{
		super();
		this.x = x;
		this.y = y;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("_sans", 12, color);
		width = 600;
		height = 50;
		multiline = true;
		text = "RAM Usage: ...";
		lastTime = openfl.Lib.getTimer();
		addEventListener(Event.ENTER_FRAME, onEnterFrame);
	}

	static function currentMB():Float
	{
		#if (windows && cpp)
		var bytes:Float = untyped __cpp__('ramUsageWorkingSet()');
		if(bytes > 0) return bytes / 1048576;
		#end
		return System.totalMemory / 1048576;
	}

	function onEnterFrame(_:Event):Void
	{
		if(!visible) return;
		var now:Int = openfl.Lib.getTimer();
		elapsedMs += now - lastTime;
		lastTime = now;
		if(elapsedMs < 500) return;
		elapsedMs = 0;

		text = "RAM Usage: " + fmt(currentMB());
	}

	// siempre en MB con 2 decimales: 350.57 MB, 1500.25 MB...
	static function fmt(mb:Float):String
	{
		var r:Int = Math.round(mb * 100);
		var dec:Int = r % 100;
		return Std.int(r / 100) + "." + (dec < 10 ? "0" : "") + dec + " MB";
	}
}

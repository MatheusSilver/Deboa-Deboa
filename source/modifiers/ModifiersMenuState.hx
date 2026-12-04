package modifiers;

import ui.FlxButton;
import flixel.util.FlxTimer;
import flixel.util.FlxColor;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.FlxSprite;
import flixel.FlxG;
import flixel.text.FlxText;

class ModifiersMenuState extends MusicBeatSubstate {
    var bg:FlxSprite;
    var panel:FlxSprite;
    var upper_bar:FlxSprite;
    var lower_bar:FlxSprite;
    var help:FlxButton;

    public var buttons:Array<ModifierButton> = [];
    public var current_button:FlxSprite;
    var current_button_id:Int = -1;

    // Mudar isso não quebra o menu ao menos que seja um valor muito alto.
    // Isso mexe com o espaçamento das colunas e linhas.
    public static final botoes_tamanho:Int = 100;

    var modifier_title:FlxText;
    var modifier_desc:FlxText;

    public function new() {
        super();

        bg = new FlxSprite().loadGraphic(Paths.image('modifiers/bg', 'preload'));
        bg.antialiasing = ClientPrefs.globalAntialiasing;
        bg.moves = false;
        add(bg);

        upper_bar = new FlxSprite(0, 0).makeGraphic(FlxG.width, 50, FlxColor.BLACK);
        lower_bar = new FlxSprite(0, 0).makeGraphic(FlxG.width, 50, FlxColor.BLACK);
		upper_bar.setPosition(0, -upper_bar.height);
		lower_bar.setPosition(0, FlxG.height);
		add(upper_bar);
		add(lower_bar);

        panel = new FlxSprite().loadGraphic(Paths.image('modifiers/panel', 'preload'));
        panel.antialiasing = ClientPrefs.globalAntialiasing;
        panel.moves = false;
        panel.x = (FlxG.width / 2) + (panel.width / 2); // haha matematica
        panel.y -= panel.height;
        panel.alpha = 0.7;
        add(panel);

        help = new FlxButton(12, FlxG.height);
		help.loadGraphic(Paths.image('buttons_base/yes_no_button', 'preload'));
		help.setGraphicSize(Std.int(help.width * 0.5));
		help.updateHitbox();
		help.alpha = 0.75;
		add(help);

		var unlockText:FlxText = new FlxText(help.x + 62, help.y, 143, Linguagem.LangUtil.getString('button_help', 'modifier', '\n'));
		unlockText.setFormat(Linguagem.LangUtil.getFont('sonic-1'), 20, 0xFFC8F5FC, CENTER);
		unlockText.scrollFactor.set();
		unlockText.y = help.y + (help.height - unlockText.height) / 2;
		add(unlockText);

        initial_tweens();
    }

    private function initial_tweens() {
        tween_bars(true);
        tween_panel(true);

        Main.mouse_allowed = true;
    }

    private function tween_bars(state:Bool) {
        FlxTween.tween(upper_bar, {y: state ? 0 : -upper_bar.height}, 0.5, {ease: FlxEase.quadOut});
		FlxTween.tween(lower_bar, {y: state ? FlxG.height-upper_bar.height : FlxG.height}, 0.5, {ease: FlxEase.quadOut});
        FlxTween.tween(help, {y: state ? lower_bar.y - 12 : FlxG.height}, 0.5, {ease: FlxEase.quadOut});
        
    }

    private function tween_panel(state:Bool) {
        final Y_POS:Float = state ? 0 : -panel.height;
        FlxTween.tween(panel, {y: Y_POS}, 0.5, {
            ease: FlxEase.quadOut,
            onComplete: function(twn:FlxTween) {
                if(state)
                    create_buttons();
            }
        });
    }

    private function create_buttons()
    {
        final colunas:Int = 3;

        final x_inicial:Float = panel.x + 28;
        final y_inicial:Float = (panel.height / 2) - 80;

        final espacamento_coluna:Float = 16 + 64;
        final espacamento_linha:Float = 20 + 64;

        for (i in 0...ModifiersManager.allModifiers.length)
        {
            var coluna:Int = i % colunas;
            var linha:Int = Std.int(i / colunas);

            var x1:Float = x_inicial + coluna * espacamento_coluna;
            var y1:Float = y_inicial + linha * espacamento_linha;

            var properties:Modifier = ModifiersManager.getAllProperties(i);
            var modifierButton:ModifierButton = new ModifierButton(
                i,
                properties.id,
                properties.name,
                ModifiersManager.isEnabled(i),
                x1,
                y1,
                properties.description,
                properties.multiplier
            );
            add(modifierButton);
            buttons.push(modifierButton);
        }

        current_button = new FlxSprite().loadGraphic(Paths.image('modifiers/botoes/invisibru'));
        current_button.antialiasing = ClientPrefs.globalAntialiasing;
        current_button.setGraphicSize(128,128);
        current_button.x = panel.x + (panel.width/2) - (current_button.width/2);
        current_button.y = upper_bar.height + 6;
        add(current_button);

        modifier_title = new FlxText(0, (current_button.y + current_button.height), panel.width - 24, '');
        modifier_title.setFormat(Paths.font('Early Gameboy.ttf'), 24);
        modifier_title.alignment = CENTER;
        modifier_title.antialiasing = ClientPrefs.globalAntialiasing;
        modifier_title.x = panel.x + (panel.width/2) - (modifier_title.width/2);
        add(modifier_title);

        modifier_desc = new FlxText(panel.x + 12, (modifier_title.y + modifier_title.height), panel.width - 24, '');
        modifier_desc.setFormat(Paths.font('letravio.ttf'), 24);
        modifier_desc.alignment = RIGHT;
        modifier_desc.antialiasing = ClientPrefs.globalAntialiasing;
        add(modifier_desc);
    }

    private function update_texts_positions() {
        current_button.setPosition(panel.x + (panel.width/2) - (current_button.width/2), upper_bar.height);
        modifier_title.setPosition(panel.x + (panel.width/2) - (modifier_title.width/2), (current_button.y + current_button.height) - 6);
        modifier_desc.setPosition(panel.x + 12, (modifier_title.y + modifier_title.height));
    }

    public override function update(elapsed:Float) {
        super.update(elapsed);

        var hovered:ModifierButton = null;

        if(Main.getMouseVisibility()) {
            for(button in buttons) {
                if(BSLTouchUtils.over(button)) {
                    hovered = button;

                    if(BSLTouchUtils.apertasimples(button))
                        button.clique();

                    break;
                }
            }
        }

        var id:Int = hovered != null ? hovered.id : -1;
        if(id != current_button_id) {
            current_button_id = id;

            if(hovered != null) {
                current_button.loadGraphic(hovered.botao.graphic);
                current_button.setGraphicSize(botoes_tamanho, botoes_tamanho);
                current_button.updateHitbox();
                modifier_title.text = hovered.name;
                modifier_desc.text = hovered.desc;
            } else {
                current_button.loadGraphic(Paths.image('modifiers/botoes/invisibru'));
                modifier_title.text = modifier_desc.text = '';
            }

            update_texts_positions();
        }

        if(BSLTouchUtils.apertasimples(help)) {
            openSubState(new PopUpSubState('modifier_help', 'modifier_help', function()
            {
                closeSubState();
            }, 100, true));
        }

        if(controls.BACK #if android || FlxG.android.justReleased.BACK #end) {
            GlobalSoundManager.play(cancelMenu);

            tween_bars(true);
            tween_panel(true);
            new FlxTimer().start(0.8, function(tmr:FlxTimer){
				if(FreeplayState.modifiersOpened)
                    FreeplayState.modifiersOpened = false;
                else
                    MenuHistoria.modifiersOpened = false;

                close();
			});
        }
    }
}

class ModifierButton extends FlxSpriteGroup
{
    public var id:Int;
    public var nameID:String;
    public var name:String;
    public var enabled:Bool;
    public var desc:String;
    public var multiplier:Float;
    public var botao:FlxSprite;
    var x1:Float;
    var y1:Float;

    public function new(id:Int, nameID:String, name:String, enabled:Bool, x1:Float, y1:Float, desc:String, multiplier:Float)
    {
        super(x1, y1);
        this.id = id;
        this.name = normalizar_acentos(name); // A fonte utilizada no design não suporta acentuação.
        this.nameID = nameID;
        this.enabled = enabled;
        this.desc=desc;
        this.multiplier = multiplier;

        botao = new FlxSprite(0,0);
        botao.antialiasing = ClientPrefs.globalAntialiasing;
        botao.loadGraphic(Paths.image("modifiers/botoes/"+nameID));
        botao.shader = enabled ? null : Shaders.GrayscaleShader.shared;
        botao.setGraphicSize(ModifiersMenuState.botoes_tamanho, ModifiersMenuState.botoes_tamanho);
        botao.updateHitbox();
        botao.alpha = 0.6;
        add(botao);
    }

    private function normalizar_acentos(string:String):String {
        var replacements = [
            "á" => "a", "é" => "e", "í" => "i", "ó" => "o", "ú" => "u",
            "Á" => "A", "É" => "E", "Í" => "I", "Ó" => "O", "Ú" => "U"
        ];

        for (accent in replacements.keys()) {
            string = string.split(accent).join(replacements.get(accent));
        }

        return string;
    }

    public function clique()
    {
		GlobalSoundManager.play(confirmMenu);
        if(enabled)
            ModifiersManager.removeModifier(id);
        else
            ModifiersManager.setModifier(id);

        change_status();
    }

    private function change_status():Void {
        enabled = ModifiersManager.isEnabled(id);
        botao.shader = enabled ? null : Shaders.GrayscaleShader.shared;
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        if(Main.getMouseVisibility()) {
            if(BSLTouchUtils.over(botao))
                botao.alpha = 1;
            else
                botao.alpha = 0.6;
        }
    }
}

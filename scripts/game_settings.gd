class_name GameSettings
extends Node

# ==============================================================================
# GAME SETTINGS (video, language and controls)
# ==============================================================================
# Owns the `[video]`, `[language]` and `[input]` sections of
# `user://settings.cfg`. The `[display]` section stays in SettingsPanel and the
# `[vfx]` toggles in VfxSettings; every writer loads the file before saving, so
# none of them replaces the other sections.
#
# It is a lazily created singleton instead of an autoload on purpose: the editor
# can be open while these files change, and a missing autoload identifier makes
# every script that references it fail to parse. `get_instance()` adds the node
# to the tree the first time a screen asks for it, so F5 picks everything up
# without reopening the project.
#
# Language is a plain dictionary, not `TranslationServer`: the UI is small and
# its texts already live in scenes and scripts. Labels carry a `locale_key`
# metadata and `localize_tree()` re-applies them after a switch; the screens
# rebuild their dynamic texts (slot summaries, shop rows, prompts) on
# `language_changed`.

## Emitted after the language changes and the static labels are refreshed.
signal language_changed
## Emitted when the graphics quality changes, so the particle emitters adapt.
signal quality_changed
## Emitted after a key is remapped or the defaults are restored.
signal input_changed
## Emitted when the debug tools of the settings panel are switched on or off.
signal debug_tools_changed(enabled: bool)

const SETTINGS_PATH := "user://settings.cfg"

enum Vsync { OFF, ON, ADAPTIVE }
enum Quality { LOW, HIGH }

## FPS caps offered in the panel; 0 means "no limit".
const FPS_LIMITS: Array[int] = [0, 30, 60, 120, 144]

## Remappable keys, in panel order. The slot is the index inside the action's
## key event list (movement is D then A, inventory is Tab then I).
const ACTION_SLOTS: Array[Dictionary] = [
	{"action": "movement", "slot": 0, "label": "controls.move_right"},
	{"action": "movement", "slot": 1, "label": "controls.move_left"},
	{"action": "attack", "slot": 0, "label": "controls.attack"},
	{"action": "guard", "slot": 0, "label": "controls.guard"},
	{"action": "guard", "slot": 1, "label": "controls.guard_alt"},
	{"action": "interact", "slot": 0, "label": "controls.interact"},
	{"action": "inventory", "slot": 0, "label": "controls.inventory"},
	{"action": "inventory", "slot": 1, "label": "controls.inventory_alt"},
	{"action": "use_slot_1", "slot": 0, "label": "controls.slot_1"},
	{"action": "use_slot_2", "slot": 0, "label": "controls.slot_2"},
	{"action": "use_slot_3", "slot": 0, "label": "controls.slot_3"},
]

## English first, Spanish second. Format strings keep their `%` placeholders.
const TRANSLATIONS := {
	"settings.title": ["Settings", "Ajustes"],
	"settings.window_mode": ["Window mode", "Modo de ventana"],
	"settings.windowed": ["Windowed", "Ventana"],
	"settings.fullscreen": ["Fullscreen", "Pantalla completa"],
	"settings.borderless": ["Borderless fullscreen", "Pantalla completa sin bordes"],
	"settings.resolution": ["Resolution", "Resolución"],
	"settings.vsync": ["VSync", "VSync"],
	"settings.vsync_off": ["Off", "Desactivado"],
	"settings.vsync_on": ["On", "Activado"],
	"settings.vsync_adaptive": ["Adaptive", "Adaptativo"],
	"settings.fps": ["FPS limit", "Límite de FPS"],
	"settings.fps_unlimited": ["Unlimited", "Sin límite"],
	"settings.quality": ["Graphics quality", "Calidad gráfica"],
	"settings.quality_low": ["Low", "Baja"],
	"settings.quality_high": ["High", "Alta"],
	"settings.language": ["Language", "Idioma"],
	"settings.music": ["Music volume", "Volumen de música"],
	"settings.sfx": ["SFX volume", "Volumen de efectos"],
	"settings.leaves": ["Leaf particles", "Partículas de hojas"],
	"settings.physics": ["Enhanced VFX physics", "Físicas VFX mejoradas"],
	"settings.debug_tools": ["Debug tools", "Herramientas de desarrollo"],
	"settings.controls": ["Controls", "Controles"],
	"settings.reset_keys": ["Reset keys", "Restaurar teclas"],
	"settings.press_key": ["Press a key…", "Pulsa una tecla…"],
	"settings.back": ["Back", "Volver"],
	"controls.move_right": ["Move right", "Mover a la derecha"],
	"controls.move_left": ["Move left", "Mover a la izquierda"],
	"controls.attack": ["Attack", "Atacar"],
	"controls.guard": ["Defend", "Defenderse"],
	"controls.guard_alt": ["Defend (2nd)", "Defenderse (2.º)"],
	"controls.mouse_left": ["Left click", "Clic izquierdo"],
	"controls.mouse_right": ["Right click", "Clic derecho"],
	"controls.mouse_middle": ["Middle click", "Clic central"],
	"controls.interact": ["Interact", "Interactuar"],
	"controls.inventory": ["Inventory", "Inventario"],
	"controls.inventory_alt": ["Inventory (2nd)", "Inventario (2.ª)"],
	"controls.slot_1": ["Slot 1", "Hueco 1"],
	"controls.slot_2": ["Slot 2", "Hueco 2"],
	"controls.slot_3": ["Slot 3", "Hueco 3"],
	"menu.new_game": ["New Game", "Nueva partida"],
	"menu.continue": ["Continue", "Continuar"],
	"menu.load": ["Load", "Cargar"],
	"menu.settings": ["Settings", "Ajustes"],
	"menu.help": ["Help", "Ayuda"],
	"menu.quit": ["Quit", "Salir"],
	"help.title": ["How to play", "Cómo jugar"],
	"help.subtitle": [
		"A quick guide to survive your first run",
		"Una guía rápida para sobrevivir a tu primera partida",
	],
	"help.goal_title": ["Goal", "Objetivo"],
	"help.goal_body": [
		"Survive a run through an endless, ever-changing world. Distance is measured in metres, and the farther you travel the stronger and more numerous the enemies become. You can save and quit from the pause menu, and three run slots are available.",
		"Sobrevive a una partida por un mundo infinito y cambiante. La distancia se mide en metros y, cuanto más avanzas, más fuertes y numerosos son los enemigos. Puedes guardar y salir desde el menú de pausa; hay tres huecos de partida.",
	],
	"help.controls_title": ["Controls", "Controles"],
	"help.controls_body": [
		"A / D — move · Space / W — jump · Shift — run\nLeft click — attack · Right click / E — guard and parry\nF — interact (castle doors, stairs, shops, bushes)\nTab / I — inventory · 1 / 2 / 3 — use consumable\nEsc — pause · ← / → — change passive page",
		"A / D — moverse · Espacio / W — saltar · Mayús — correr\nClic izquierdo — atacar · Clic derecho / E — defender y parar\nF — interactuar (puertas del castillo, escaleras, tiendas, arbustos)\nTab / I — inventario · 1 / 2 / 3 — usar consumible\nEsc — pausa · ← / → — cambiar página de pasivas",
	],
	"help.world_title": ["World and progression", "Mundo y progresión"],
	"help.world_body": [
		"Biomes change as you walk: meadow, red forest, desert, snow and cemetery. Each castle hides a multi-floor dungeon with a boss and a reward. Farther zones raise enemy health, damage and numbers.",
		"Los biomas cambian al avanzar: pradera, bosque rojo, desierto, nieve y cementerio. Cada castillo esconde una mazmorra de varios pisos con un jefe y una recompensa. Las zonas lejanas aumentan la salud, el daño y el número de enemigos.",
	],
	"help.days_title": ["Days and nights", "Días y noches"],
	"help.days_body": [
		"A full cycle lasts 8 minutes: 5 of daylight and 3 of night. The HUD shows the current day and a cycle bar. Nights are darker and more dangerous, and the day counter rises at dawn.",
		"Un ciclo completo dura 8 minutos: 5 de día y 3 de noche. El HUD muestra el día actual y una barra de ciclo. La noche es más oscura y peligrosa, y el contador de día sube al amanecer.",
	],
	"help.structures_title": ["Structures", "Estructuras"],
	"help.structures_body": [
		"Castles have several floors with black doors and stairs: press F at the door to enter and at the stairs to go up, and the last floor holds the boss. Merchant stalls sell items with F, and crates drop loot when broken.",
		"Los castillos tienen varios pisos con puertas negras y escaleras: pulsa F en la puerta para entrar y en las escaleras para subir; el último piso tiene al jefe. Los puestos de mercader venden objetos con F y las cajas sueltan botín al romperse.",
	],
	"help.combat_title": ["Combat", "Combate"],
	"help.combat_body": [
		"Attacks chain in a three-hit combo; the third is a stab. Guard blocks frontal hits, and a well-timed guard becomes a parry that turns the blow back. Watch your stamina: attacking and guarding spend it. Enemies can grab you; follow the prompt to escape. Some enemies poison, burn, chill or slow.",
		"Los ataques encadenan en un combo de tres golpes; el tercero es una estocada. La guardia bloquea golpes frontales y, si se pulsa a tiempo, se convierte en un parry que devuelve el golpe. Vigila la estamina: atacar y defender la gastan. Los enemigos pueden agarrarte; sigue el aviso para escapar. Algunos enemigos envenenan, queman, congelan o ralentizan.",
	],
	"help.items_title": ["Items", "Objetos"],
	"help.items_body": [
		"Consumables occupy 3 slots and are used with 1–3. Passives (collectables) equip automatically in the passive grid and never repeat. Enemies, crates and bosses drop loot and coins; some passives are boss-exclusive.",
		"Los consumibles ocupan 3 huecos y se usan con 1–3. Las pasivas (coleccionables) se equipan solas en la rejilla de pasivas y no se repiten. Los enemigos, las cajas y los jefes sueltan botín y monedas; algunas pasivas son exclusivas de jefe.",
	],
	"help.bosses_title": ["Bosses", "Jefes"],
	"help.bosses_body": [
		"The last floor of each castle holds a boss arena. Bosses have their own patterns and a health bar: dodge red telegraphs, guard and parry their blows, and strike after their combos. Some bosses guard an exclusive passive, and it always drops when that boss is defeated.",
		"El último piso de cada castillo tiene una arena de jefe. Los jefes tienen sus propios patrones y una barra de vida: esquiva los avisos rojos, bloquea y haz parry a sus golpes y ataca tras sus combos. Algunos jefes guardan una pasiva exclusiva y siempre cae al derrotarlos.",
	],
	"help.saves_title": ["Saving", "Guardado"],
	"help.saves_body": [
		"Pause with Esc and choose Save and quit to write the current run. Continue loads the most recent slot; Load lets you pick or erase any of the three slots. A run ends when you die, and its slot is erased.",
		"Pulsa Esc para pausar y elige Guardar y salir para escribir la partida actual. Continuar carga el hueco más reciente; Cargar permite elegir o borrar cualquiera de los tres huecos. Una partida termina al morir y su hueco se borra.",
	],
	"menu.new_world": ["New world", "Mundo nuevo"],
	"menu.seed_label": ["World seed (empty = random)", "Semilla del mundo (vacío = aleatoria)"],
	"menu.empty_random": ["Empty = random", "Vacío = aleatoria"],
	"menu.back": ["Back", "Volver"],
	"menu.start": ["Start", "Empezar"],
	"menu.load_run": ["Load run", "Cargar partida"],
	"menu.overwrite_run": [
		"No free slots — overwrite which run?",
		"Sin huecos libres — ¿qué partida sobrescribir?",
	],
	"menu.erase": ["Erase", "Borrar"],
	"menu.slot_empty": ["Slot %d — Empty", "Hueco %d — Vacío"],
	"menu.slot_summary": ["Slot %d — %d m · %d coins", "Hueco %d — %d m · %d monedas"],
	"pause.title": ["Paused", "En pausa"],
	"pause.resume": ["Resume", "Reanudar"],
	"pause.settings": ["Settings", "Ajustes"],
	"pause.save_quit": ["Save and quit", "Guardar y salir"],
	"death.title": ["You died", "Has muerto"],
	"death.subtitle": ["The run is over.", "La partida ha terminado."],
	"death.stats": ["Seed %d · %d coins", "Semilla %d · %d monedas"],
	"death.menu": ["Exit to title", "Salir al título"],
	"inv.consumables": ["Consumables", "Consumibles"],
	"inv.collectibles": ["Collectibles", "Coleccionables"],
	"inv.empty": ["Empty", "Vacío"],
	"inv.empty_hint": [
		"Pick up items in the world to see them here.",
		"Recoge objetos del mundo para verlos aquí.",
	],
	"inv.page": ["Page %d/%d", "Página %d/%d"],
	"shop.title": ["Merchant", "Mercader"],
	"shop.coins": ["%d coins", "%d monedas"],
	"shop.hint": [
		"W/S pick · E buy · F leave",
		"W/S elegir · E comprar · F salir",
	],
	"shop.sold_out": ["Sold out", "Agotado"],
	"shop.no_coins": ["Not enough coins", "Sin monedas suficientes"],
	"shop.no_slot": ["No free slot", "Sin hueco libre"],
	"shop.bought": ["Bought %s", "Comprado %s"],
	"shop.sold": ["sold", "vendido"],
	"prompt.enter": ["F: enter", "F: entrar"],
	"prompt.exit": ["F: exit", "F: salir"],
	"prompt.shop": ["F: shop", "F: tienda"],
	"hud.page": ["Page %d/%d", "Página %d/%d"],
	"hud.day": ["DAY %d", "DÍA %d"],
	"hud.inventory_full": ["Inventory full", "Inventario lleno"],
	"hud.cannot_pickup": ["Cannot pick it up", "No se puede recoger"],
	"stats.damage": ["Damage", "Daño"],
	"stats.attack_speed": ["Atk. speed", "Vel. ataque"],
	"stats.crit_damage": ["Crit. damage", "Daño crítico"],
	"stats.crit_chance": ["Crit. chance", "Prob. crítico"],
	"stats.speed": ["Speed", "Velocidad"],
	"stats.luck": ["Luck", "Suerte"],
	"hud.poisoned": ["POISONED %ds", "ENVENENADO %ds"],
	"grab.mash": ["Mash to break free!", "¡Pulsa rápido!"],
	"grab.sequence": ["Press in order!", "¡Pulsa en orden!"],
	"grab.alternate": ["Shake it off!", "¡Sacúdetelo!"],
	"grab.timing": ["Push on green!", "¡Empuja en el verde!"],
	"grab.react": ["Fend it off!", "¡Quítatelo!"],
	"grab.pull": ["Pull away!", "¡Tira hacia atrás!"],
	"grab.hold": ["HOLD", "MANTÉN"],
	"grab.free": ["FREE!", "¡LIBRE!"],
	"grab.space": ["SPACE", "ESPACIO"],
	"dungeon.floor": ["Floor %d", "Planta %d"],
	"dungeon.boss": ["Boss", "Jefe"],
	"dungeon.boss_health": ["Boss  %d / %d", "Jefe  %d / %d"],
	"debug.hint": [
		"speed %s · immortal %s · KP7/KP8/KP9 speed half/reset/double · KP4/KP6 quick travel · KP5 immortal · KP3 next structure/door · KP. items · Ctrl+. next castle · KP0 next biome",
		"velocidad %s · inmortal %s · KP7/KP8/KP9 velocidad mitad/normal/doble · KP4/KP6 viaje rápido · KP5 inmortal · KP3 siguiente estructura/puerta · KP. objetos · Ctrl+. siguiente castillo · KP0 siguiente bioma",
	],
	"debug.picker_title": ["Debug items", "Objetos de depuración"],
	"debug.picker_hint": [
		"Click an item to get it · Esc or KP. closes",
		"Haz clic en un objeto para darlo · Esc o KP. cierra",
	],
	"debug.picker_given": ["Given: %s", "Dado: %s"],
	"debug.picker_full": ["No free slot", "Sin hueco libre"],
	"debug.immortal_no": ["no", "no"],
	"debug.immortal_yes": ["yes", "sí"],
	"debug.info": [
		"pos %d, %d · tile %d, %d · chunk %s · seed %d · diff %.2fx · %d fps",
		"pos %d, %d · casilla %d, %d · chunk %s · semilla %d · dif %.2fx · %d fps",
	],
	"debug.info_unknown": [
		"pos -, - · tile -, - · chunk - · seed %d · %d fps",
		"pos -, - · casilla -, - · chunk - · semilla %d · %d fps",
	],
	"debug.loadout_button": ["Apply T-0054 items", "Aplicar objetos T-0054"],
	"debug.loadout_applied": ["T-0054 applied", "T-0054 aplicado"],
	"debug.loadout_tooltip": [
		"Clear inventory/passives and apply the 14 T-0054 items",
		"Vacía el inventario y las pasivas y aplica los 14 objetos de T-0054",
	],
	# Item names and descriptions, keyed by `Items.id` (.tres and shop).
	"item.adn_hombre_lobo.name": ["Werewolf DNA", "ADN de hombre lobo"],
	"item.adn_hombre_lobo.desc": [
		"At night: +15% attack and +15% speed.",
		"De noche: +15 % de ataque y +15 % de velocidad.",
	],
	"item.alma_pena.name": ["Wandering Soul", "Alma en pena"],
	"item.alma_pena.desc": [
		"Your hits deal 10% more damage to enemies affected by any damage-over-time.",
		"Tus golpes hacen un 10 % más de daño a enemigos afectados por daño en el tiempo.",
	],
	"item.amuleto_ataque.name": ["Attack Amulet", "Amuleto de ataque"],
	"item.amuleto_ataque.desc": ["Adds 6 damage to each hit.", "Añade 6 de daño a cada golpe."],
	"item.amuleto_critico.name": ["Critical Amulet", "Amuleto crítico"],
	"item.amuleto_critico.desc": [
		"20% chance of a critical hit (x1.8 damage).",
		"20 % de probabilidad de golpe crítico (x1,8 de daño).",
	],
	"item.amuleto_furia.name": ["Fury Amulet", "Amuleto de furia"],
	"item.amuleto_furia.desc": ["Adds 12 damage to each hit.", "Añade 12 de daño a cada golpe."],
	"item.anillo_vigor.name": ["Vigor Ring", "Anillo de vigor"],
	"item.anillo_vigor.desc": [
		"Restores 2 stamina per second.",
		"Restaura 2 de aguante por segundo.",
	],
	"item.arco_basico.name": ["Basic Bow", "Arco básico"],
	"item.arco_basico.desc": [
		"The first enemy you hit in melee is locked on: the bow fires an arrow at it every 3 seconds until it dies.",
		"El primer enemigo al que golpeas cuerpo a cuerpo queda fijado: el arco le dispara una flecha cada 3 segundos hasta que muera.",
	],
	"item.armadura_ligera.name": ["Light Armor", "Armadura ligera"],
	"item.armadura_ligera.desc": ["Reduces damage taken by 25%.", "Reduce el daño recibido un 25 %."],
	"item.armadura_pesada.name": ["Heavy Armor", "Armadura pesada"],
	"item.armadura_pesada.desc": ["Reduces damage taken by 40%.", "Reduce el daño recibido un 40 %."],
	"item.bebida_tonificante.name": ["Tonic Drink", "Bebida tónica"],
	"item.bebida_tonificante.desc": [
		"Restores 20 health and 20 stamina.",
		"Restaura 20 de salud y 20 de aguante.",
	],
	"item.burbuja_rana.name": ["Frog Bubble", "Burbuja de rana"],
	"item.burbuja_rana.desc": [
		"At the end of the combo, launches 3 saliva projectiles in a fan (15% of base damage each) that pierce all enemies.",
		"Al final del combo, lanza 3 proyectiles de saliva en abanico (15 % del daño base cada uno) que atraviesan a todos los enemigos.",
	],
	"item.cadena_perpetua.name": ["Life Sentence", "Cadena perpetua"],
	"item.cadena_perpetua.desc": [
		"For 20 seconds, the next enemy that hits you is burned. If it was already burning, it is immobilized for 2 seconds.",
		"Durante 20 segundos, el siguiente enemigo que te golpee se quema. Si ya estaba ardiendo, queda inmovilizado 2 segundos.",
	],
	"item.capa_caza.name": ["Hunter's Cloak", "Capa del cazador"],
	"item.capa_caza.desc": [
		"Increases maximum health by 10 and maximum stamina by 5.",
		"Aumenta la salud máxima en 10 y el aguante máximo en 5.",
	],
	"item.capa_inv.name": ["Cloak of Invisibility", "Capa de invisibilidad"],
	"item.capa_inv.desc": [
		"For 2 seconds, the next hit you receive is ignored.",
		"Durante 2 segundos, el siguiente golpe que recibas se ignora.",
	],
	"item.cazador.name": ["Hunter's Faith", "Fe del cazador"],
	"item.cazador.desc": [
		"Deal 20% more damage to enemies below 30% health.",
		"Haces un 20 % más de daño a enemigos por debajo del 30 % de salud.",
	],
	"item.cenizas_sufrimiento.name": ["Ashes of Suffering", "Cenizas del sufrimiento"],
	"item.cenizas_sufrimiento.desc": [
		"Every hit applies a burn for 20% of the hit's damage per second during 5 seconds. It stacks up to 5 times.",
		"Cada golpe aplica una quemadura del 20 % del daño del golpe por segundo durante 5 segundos. Se acumula hasta 5 veces.",
	],
	"item.codice_bromista.name": ["Trickster's Codex", "Códice del embaucador"],
	"item.codice_bromista.desc": [
		"Up to 3 jumps charge projectiles for the next attack: each projectile deals 5% of your attack and grants +5% movement speed for 3 seconds (max +15%).",
		"Hasta 3 saltos cargan proyectiles para el siguiente ataque: cada proyectil hace un 5 % de tu ataque y da +5 % de velocidad durante 3 segundos (máx. +15 %).",
	],
	"item.codicia.name": ["Greed", "Codicia"],
	"item.codicia.desc": [
		"Gain 1 extra coin each time you kill an enemy.",
		"Ganas 1 moneda extra cada vez que matas a un enemigo.",
	],
	"item.colgante_hierro.name": ["Iron Pendant", "Colgante de hierro"],
	"item.colgante_hierro.desc": [
		"Increases max health by 25. Does not heal.",
		"Aumenta la salud máxima en 25. No cura.",
	],
	"item.colmillo_lobo.name": ["Wolf Fang", "Colmillo de lobo"],
	"item.colmillo_lobo.desc": ["Increases attack by 3.", "Aumenta el ataque en 3."],
	"item.condensador_tormenta.name": ["Storm Capacitor", "Condensador de tormenta"],
	"item.condensador_tormenta.desc": [
		"Hits stick a storm charge to the enemy for 6 s. Every 1 s, each charge fires a fast bolt (50% of your attack) at the nearest uncharged enemy within 12 m; bolts never target an enemy that already carries a charge or that another bolt is flying to. The hit leaves another charge. Every 1 s, charges within 10 m of each other form chains: every charged enemy takes 20% of your attack, doubled while it carries a charge.",
		"Los golpes pegan una carga de tormenta al enemigo durante 6 s. Cada 1 s, cada carga dispara un proyectil veloz (50 % de tu ataque) al enemigo sin carga más cercano a 12 m; nunca se lanza a un enemigo que ya lleva carga ni a uno al que ya vuela otro proyectil. El impacto deja otra carga. Cada 1 s, las cargas a 10 m o menos forman cadenas: cada enemigo con carga recibe un 20 % de tu ataque, el doble mientras lleva carga.",
	],
	"item.venom_bloom.name": ["Venom Bloom", "Floración venenosa"],
	"item.venom_bloom.desc": [
		"When the stab (third combo hit) starts, it releases a wide fan of poison 9 m forward (±65°), hit or miss: every enemy inside takes 4 poison per second for 4 s.",
		"Cuando empieza la estocada (tercer golpe del combo), lanza un abanico amplio de veneno 9 m hacia delante (±65°), acierte o falle: todo enemigo dentro recibe 4 de veneno por segundo durante 4 s.",
	],
	"item.corazon_hierro.name": ["Iron Heart", "Corazón de hierro"],
	"item.corazon_hierro.desc": [
		"Increases your max health by 25 and heals you for the same amount.",
		"Aumenta tu salud máxima en 25 y te cura esa misma cantidad.",
	],
	"item.corazon_mucosil.name": ["Mucus Essence", "Esencia de mucosidad"],
	"item.corazon_mucosil.desc": [
		"Doubles the mucus particles you have.",
		"Duplica las partículas de moco que tienes.",
	],
	"item.craneo.name": ["Skull", "Cráneo"],
	"item.craneo.desc": [
		"Loses 20 maximum health. Every hit taken reflects 5% of your current health to the attacker.",
		"Pierdes 20 de salud máxima. Cada golpe recibido refleja al atacante el 5 % de tu salud actual.",
	],
	"item.espinas.name": ["Thorns", "Espinas"],
	"item.espinas.desc": [
		"Returns 20% of damage taken to the attacker. Maximum 15 damage and 2 second cooldown.",
		"Devuelve al atacante el 20 % del daño recibido. Máximo 15 de daño y 2 segundos de recarga.",
	],
	"item.fuerza_bosque.name": ["Forest's Might", "Fuerza del bosque"],
	"item.fuerza_bosque.desc": [
		"Summons an invulnerable rat every 15 seconds. It follows you for 8 seconds, deals 3 damage every 0.5 seconds and blocks enemy projectiles.",
		"Invoca una rata invulnerable cada 15 segundos. Te sigue durante 8 segundos, hace 3 de daño cada 0,5 segundos y bloquea los proyectiles enemigos.",
	],
	"item.garras_lobo.name": ["Wolf Claws", "Garras de lobo"],
	"item.garras_lobo.desc": [
		"Below 30% health, attack increases by 20%.",
		"Por debajo del 30 % de salud, el ataque aumenta un 20 %.",
	],
	"item.guantelete.name": ["Gauntlet", "Guantelete"],
	"item.guantelete.desc": [
		"Every fifth attack in the rotation, the next hit deals double damage.",
		"Cada quinto ataque de la rotación, el siguiente golpe hace el doble de daño.",
	],
	"item.ira_guardian.name": ["Guardian's Wrath", "Ira del guardián"],
	"item.ira_guardian.desc": [
		"When you block an attack, you deal 30% more damage for 10 seconds.",
		"Cuando bloqueas un ataque, haces un 30 % más de daño durante 10 segundos.",
	],
	"item.lengua_rana.name": ["Frog Tongue", "Lengua de rana"],
	"item.lengua_rana.desc": [
		"Hitting an enemy slows it down for 3 s.",
		"Al golpear a un enemigo, lo ralentizas 3 s.",
	],
	"item.maestria_distancia.name": ["Ranged Mastery", "Maestría a distancia"],
	"item.maestria_distancia.desc": [
		"Projectiles deal 15% more damage when you hit from outside the enemy's reach.",
		"Los proyectiles hacen un 15 % más de daño cuando aciertas desde fuera del alcance del enemigo.",
	],
	"item.mangual.name": ["Flail", "Mangual"],
	"item.mangual.desc": ["Increases attack damage by 2.", "Aumenta el daño de ataque en 2."],
	"item.maza.name": ["Mace", "Maza"],
	"item.maza.desc": ["Increases attack by 2.", "Aumenta el ataque en 2."],
	"item.moco.name": ["Mucus", "Moco"],
	"item.moco.desc": [
		"You permanently emit mucus particles.",
		"Emites partículas de moco de forma permanente.",
	],
	"item.moco_compacto.name": ["Compact Mucus", "Moco compacto"],
	"item.moco_compacto.desc": [
		"More mucus particles: each particle gives you defense.",
		"Más partículas de moco: cada partícula te da defensa.",
	],
	"item.pena.name": ["Sorrow", "Pena"],
	"item.pena.desc": [
		"When a target has more than 3 normal burns, it receives a special burn 25% stronger that does not count towards the limit.",
		"Cuando un objetivo tiene más de 3 quemaduras normales, recibe una quemadura especial un 25 % más fuerte que no cuenta para el límite.",
	],
	"item.piedra_oro.name": ["Gold Stone", "Piedra de oro"],
	"item.piedra_oro.desc": [
		"Increases the chance of an enemy dropping a coin on death by 10%.",
		"Aumenta un 10 % la probabilidad de que un enemigo suelte una moneda al morir.",
	],
	"item.piel_lobo.name": ["Wolf Pelt", "Piel de lobo"],
	"item.piel_lobo.desc": [
		"Increases max health by 15 and max stamina by 5. Does not heal.",
		"Aumenta la salud máxima en 15 y el aguante máximo en 5. No cura.",
	],
	"item.pies_ligeros.name": ["Light Feet", "Pies ligeros"],
	"item.pies_ligeros.desc": [
		"Increases your movement speed by 10%.",
		"Aumenta tu velocidad de movimiento un 10 %.",
	],
	"item.pocion_cura.name": ["Healing Potion", "Poción curativa"],
	"item.pocion_cura.desc": ["Restores 20 health.", "Restaura 20 de salud."],
	"item.pocion_cura_mayor.name": ["Greater Healing Potion", "Poción curativa mayor"],
	"item.pocion_cura_mayor.desc": ["Restores 50 health.", "Restaura 50 de salud."],
	"item.pocion_cura_perfecta.name": ["Perfect Healing Potion", "Poción curativa perfecta"],
	"item.pocion_cura_perfecta.desc": ["Restores 100 health.", "Restaura 100 de salud."],
	"item.pocion_mocos.name": ["Mucus Potion", "Poción de moco"],
	"item.pocion_mocos.desc": [
		"Increases jump for 60 s and leaves the player emitting mucus particles.",
		"Aumenta el salto durante 60 s y deja al jugador emitiendo partículas de moco.",
	],
	"item.pocion_stamina.name": ["Stamina Potion", "Poción de aguante"],
	"item.pocion_stamina.desc": ["Restores 20 stamina.", "Restaura 20 de aguante."],
	"item.pocion_stamina_mayor.name": ["Greater Stamina Potion", "Poción de aguante mayor"],
	"item.pocion_stamina_mayor.desc": ["Restores 50 stamina.", "Restaura 50 de aguante."],
	"item.pocion_stamina_perfecta.name": ["Perfect Stamina Potion", "Poción de aguante perfecta"],
	"item.pocion_stamina_perfecta.desc": ["Restores 100 stamina.", "Restaura 100 de aguante."],
	"item.proyectil_tercer_golpe.name": ["Third-Hit Projectile", "Proyectil del tercer golpe"],
	"item.proyectil_tercer_golpe.desc": [
		"Every third attack in the rotation launches a projectile that deals 25% of your damage.",
		"Cada tercer ataque de la rotación lanza un proyectil que hace un 25 % de tu daño.",
	],
	"item.pulso_vampirico.name": ["Sanguine Ruby", "Rubí sanguíneo"],
	"item.pulso_vampirico.desc": [
		"Recovers 2 health with each successful hit.",
		"Recupera 2 de salud con cada golpe acertado.",
	],
	"item.rafaga.name": ["Burst", "Ráfaga"],
	"item.rafaga.desc": [
		"Every third attack launches three projectiles in a fan. Each one deals 15% of your damage.",
		"Cada tercer ataque lanza tres proyectiles en abanico. Cada uno hace un 15 % de tu daño.",
	],
	"item.saliva_rana.name": ["Frog Saliva", "Saliva de rana"],
	"item.saliva_rana.desc": [
		"At the end of the combo, launches a saliva projectile (25% of base damage) that pierces all enemies.",
		"Al final del combo, lanza un proyectil de saliva (25 % del daño base) que atraviesa a todos los enemigos.",
	],
	"item.segundo_aliento.name": ["Second Wind", "Segundo aliento"],
	"item.segundo_aliento.desc": [
		"If you drop below 30% health, you recover 2 health per second.",
		"Si bajas del 30 % de salud, recuperas 2 de salud por segundo.",
	],
	"item.talisman_regen.name": ["Regeneration Talisman", "Talismán de regeneración"],
	"item.talisman_regen.desc": ["Recovers 1 health per second.", "Recupera 1 de salud por segundo."],
	"item.tapoarrabos.name": ["Root Grabbers", "Atrapa raíces"],
	"item.tapoarrabos.desc": ["Increases max stamina by 10.", "Aumenta el aguante máximo en 10."],
	"item.teleport.name": ["Teleport", "Teletransporte"],
	"item.teleport.desc": [
		"After a 0.6-second cast, teleports you 500 m forward.",
		"Tras 0,6 segundos de canalización, te teletransporta 500 m hacia delante.",
	],
	"item.tuberculos_cutaneos.name": ["Skin Tubercles", "Tubérculos cutáneos"],
	"item.tuberculos_cutaneos.desc": [
		"When you take damage, you release a poison cloud on the ground that damages enemies.",
		"Cuando recibes daño, liberas una nube de veneno en el suelo que daña a los enemigos.",
	],
	"item.una_ogro.name": ["Ogre Nail", "Uña de ogro"],
	"item.una_ogro.desc": ["Increases speed by 5.", "Aumenta la velocidad en 5."],
	"item.vampirismo.name": ["Vampirism", "Vampirismo"],
	"item.vampirismo.desc": [
		"You recover 2 health each time you kill an enemy.",
		"Recuperas 2 de salud cada vez que matas a un enemigo.",
	],
	"item.venganza.name": ["Vengeance", "Venganza"],
	"item.venganza.desc": [
		"Reaching 0 stamina opens a 20-second window with 20% critical chance. It closes when stamina returns above 75%.",
		"Al llegar a 0 de aguante se abre una ventana de 20 segundos con un 20 % de probabilidad de crítico. Se cierra cuando el aguante vuelve por encima del 75 %.",
	],
	"item.vigorizing_pie.name": ["Vigorizing Pie", "Pastel vigorizante"],
	"item.vigorizing_pie.desc": [
		"Restores 40 health and 40 stamina.",
		"Restaura 40 de salud y 40 de aguante.",
	],
}

## Lazily created node, shared by every screen.
static var _instance: GameSettings = null

## VSync mode (see the `Vsync` enum).
var vsync_mode: int = Vsync.ON
## `Engine.max_fps`; 0 = unlimited.
var fps_limit: int = 0
## Particle budget of the ambient and combat effects.
var quality: int = Quality.HIGH
## "en" or "es".
var language: String = "en"
## Numpad debug tools and their notice. Off in a normal run: the settings panel
## is the switch (T-0107).
var debug_tools: bool = false
## Bus volumes, 0..1 (linear). Defaults leave room for the world SFX.
var music_volume: float = 0.7
var sfx_volume: float = 0.8

## Key codes from `project.godot`, captured before any override is applied.
var _defaults: Dictionary = {}
## Remapped key codes per action, only for the actions the player changed.
var _overrides: Dictionary = {}


func _ready() -> void:
	# Defaults first: loading the file must not overwrite the project bindings.
	_capture_default_bindings()
	_load_settings()
	_apply_video()
	_apply_all_bindings()
	# A run started in Spanish must not wait for a language switch to show it.
	localize_tree(get_tree().root if is_inside_tree() else null)


## The shared node, created on first use. Safe to call before the scene tree is
## ready (returns a detached instance in that case).
static func get_instance() -> GameSettings:
	if is_instance_valid(_instance):
		return _instance
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		_instance = GameSettings.new()
		return _instance
	_instance = tree.root.get_node_or_null("GameSettings") as GameSettings
	if _instance == null:
		_instance = GameSettings.new()
		_instance.name = "GameSettings"
		# Values are valid before the node enters the tree, so the screen that
		# creates it already reads the saved settings.
		_instance._load_settings()
		# The first screen asks for it while the root is still building the main
		# scene: `add_child()` fails there and leaves the node detached, so its
		# `_ready` (vsync, FPS cap, bindings) never ran. Wait for the root.
		if tree.root.is_node_ready():
			tree.root.add_child(_instance)
		else:
			tree.root.add_child.call_deferred(_instance)
	return _instance


# ==============================================================================
# VIDEO
# ==============================================================================
func set_vsync_mode(mode: int) -> void:
	vsync_mode = clampi(mode, Vsync.OFF, Vsync.ADAPTIVE)
	_apply_vsync()
	_save_settings()


func set_fps_limit(limit: int) -> void:
	if not FPS_LIMITS.has(limit):
		limit = 0
	fps_limit = limit
	Engine.max_fps = fps_limit
	_save_settings()


## Turns the numpad debug tools on or off while the game runs.
func set_debug_tools(enabled: bool) -> void:
	if enabled == debug_tools:
		return
	debug_tools = enabled
	_save_settings()
	debug_tools_changed.emit(debug_tools)


func set_quality(value: int) -> void:
	value = clampi(value, Quality.LOW, Quality.HIGH)
	if value == quality:
		return
	quality = value
	_save_settings()
	quality_changed.emit()


## Multiplier the emitters apply to their particle counts (T-0101).
func particle_scale() -> float:
	return 0.5 if quality == Quality.LOW else 1.0


# ==============================================================================
# AUDIO
# ==============================================================================
## The buses are created here on first use, so the rest of the game only needs
## `bus = "Music"` / `"SFX"` and the sliders work before any sound plays.
func apply_audio() -> void:
	_apply_bus("Music", music_volume)
	_apply_bus("SFX", sfx_volume)


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	_save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	_save_settings()


func _apply_bus(bus_name: String, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index == -1:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, "Master")
	# 0 would be -inf dB, which the server reports as mute; -60 is silence enough.
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.001)))


func _apply_video() -> void:
	_apply_vsync()
	Engine.max_fps = fps_limit
	apply_audio()


func _apply_vsync() -> void:
	var mode := DisplayServer.VSYNC_ENABLED
	match vsync_mode:
		Vsync.OFF:
			mode = DisplayServer.VSYNC_DISABLED
		Vsync.ADAPTIVE:
			mode = DisplayServer.VSYNC_ADAPTIVE
	DisplayServer.window_set_vsync_mode(mode)


# ==============================================================================
# LANGUAGE
# ==============================================================================
func set_language(value: String) -> void:
	var target := "es" if value == "es" else "en"
	if target == language:
		return
	language = target
	_save_settings()
	localize_tree(get_tree().root if is_inside_tree() else null)
	language_changed.emit()


## Translated text for `key` in the current language.
func tr_key(key: String) -> String:
	return tr_key_or(key, key)


## Translated text for `key`, or `fallback` when the dictionary has no entry:
## items and screens built at runtime use it so a missing key never leaks.
func tr_key_or(key: String, fallback: String) -> String:
	var entry: Array = TRANSLATIONS.get(key, [])
	if entry.is_empty():
		return fallback
	return String(entry[1] if language == "es" else entry[0])


## Re-applies every `locale_key` metadata in the tree. Static labels in the
## scenes carry the key, so a switch updates them without extra wiring.
func localize_tree(root: Node) -> void:
	if root == null:
		return
	if root.has_meta("locale_key"):
		var key := str(root.get_meta("locale_key"))
		if "text" in root:
			root.set("text", tr_key(key))
	if root is LineEdit and root.has_meta("locale_placeholder"):
		root.placeholder_text = tr_key(str(root.get_meta("locale_placeholder")))
	for child in root.get_children():
		localize_tree(child)


# ==============================================================================
# CONTROLS
# ==============================================================================
## Key codes of `action` in the current layout (overrides first).
func action_keys(action: String) -> Array:
	if _overrides.has(action):
		var override: Array = _overrides[action]
		return override
	if _defaults.has(action):
		var defaults: Array = _defaults[action]
		return defaults
	return []


## Printable label of the key bound to `action`/`slot`.
func action_key_text(action: String, slot: int) -> String:
	var keys := action_keys(action)
	if slot < 0 or slot >= keys.size():
		return "-"
	return _code_text(int(keys[slot]))


func _code_text(code: int) -> String:
	if code == 0:
		return "-"
	if code < 0:
		match -code:
			1:
				return tr_key("controls.mouse_left")
			2:
				return tr_key("controls.mouse_right")
			3:
				return tr_key("controls.mouse_middle")
			_:
				return "Mouse %d" % -code
	return OS.get_keycode_string(code)


## Rebinds one key or mouse button. The same code is removed from the other
## slots of the action, so an action can never keep two identical bindings.
func set_action_key(action: String, slot: int, keycode: int) -> void:
	if keycode == 0 or not _defaults.has(action):
		return
	var keys: Array = action_keys(action).duplicate()
	while keys.size() <= slot:
		keys.append(0)
	for i in keys.size():
		if i != slot and int(keys[i]) == keycode:
			keys[i] = 0
	keys[slot] = keycode
	_overrides[action] = keys
	_apply_action(action)
	_save_settings()
	input_changed.emit()


## Back to the keys defined in `project.godot`.
func reset_action_keys() -> void:
	_overrides.clear()
	_apply_all_bindings()
	_save_settings()
	input_changed.emit()


func _capture_default_bindings() -> void:
	_defaults.clear()
	for entry in ACTION_SLOTS:
		var action := String(entry["action"])
		if _defaults.has(action):
			continue
		var keys: Array[int] = []
		for event in InputMap.action_get_events(action):
			var code := _event_code(event)
			if code != 0:
				keys.append(code)
		_defaults[action] = keys


## Binding code of an InputMap event: keyboard code (> 0) or negative mouse
## button index (-1 left, -2 right, -3 middle); 0 for unsupported events.
func _event_code(event: InputEvent) -> int:
	var key_event := event as InputEventKey
	if key_event != null:
		return key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
	var mouse_event := event as InputEventMouseButton
	if mouse_event != null:
		return -mouse_event.button_index
	return 0


func _apply_all_bindings() -> void:
	for action in _defaults.keys():
		_apply_action(String(action))


func _apply_action(action: String) -> void:
	if not InputMap.has_action(action):
		return
	InputMap.action_erase_events(action)
	for value in action_keys(action):
		var code := int(value)
		if code == 0:
			continue
		if code < 0:
			var mouse_event := InputEventMouseButton.new()
			mouse_event.button_index = (-code) as MouseButton
			InputMap.action_add_event(action, mouse_event)
			continue
		var event := InputEventKey.new()
		event.physical_keycode = code
		InputMap.action_add_event(action, event)


# ==============================================================================
# PERSISTENCE
# ==============================================================================
func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	vsync_mode = clampi(
		int(config.get_value("video", "vsync", vsync_mode)), Vsync.OFF, Vsync.ADAPTIVE
	)
	fps_limit = int(config.get_value("video", "fps_limit", fps_limit))
	if not FPS_LIMITS.has(fps_limit):
		fps_limit = 0
	quality = clampi(int(config.get_value("video", "quality", quality)), Quality.LOW, Quality.HIGH)
	var stored_language := str(config.get_value("language", "locale", language))
	language = "es" if stored_language == "es" else "en"
	debug_tools = bool(config.get_value("debug", "tools", debug_tools))
	music_volume = clampf(float(config.get_value("audio", "music", music_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx", sfx_volume)), 0.0, 1.0)
	var bindings: Dictionary = config.get_value("input", "bindings", {})
	_overrides = bindings


func _save_settings() -> void:
	var config := ConfigFile.new()
	# Keep `[display]` (SettingsPanel) and `[vfx]` (VfxSettings).
	config.load(SETTINGS_PATH)
	config.set_value("video", "vsync", vsync_mode)
	config.set_value("video", "fps_limit", fps_limit)
	config.set_value("video", "quality", quality)
	config.set_value("language", "locale", language)
	config.set_value("input", "bindings", _overrides)
	config.set_value("debug", "tools", debug_tools)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.save(SETTINGS_PATH)

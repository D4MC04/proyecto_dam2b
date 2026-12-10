// Pestañas Diálogos y Textos: textos de translations/textos.csv (keys,es,en) agrupados, es y en lado a lado.
// Las dos salen de la misma fábrica (createTextsTab): leen y guardan igual y cada una tiene sus grupos.
// Guardar cambia solo las filas editadas: el resto del archivo se queda byte a byte igual.
"use strict";

function createTextsTab(config) {
	const CSV_PATH = "translations/textos.csv";
	const LANGS = ["es", "en"];
	// Los grupos de cada pestaña, en el orden en que se enseñan. Lo que no
	// encaja en ninguno va a "el resto de claves".
	const GROUPS = config.groups;
	// Marcas de los textos de NOVA, como en scripts/DialogText.gd: salto de página y pausa (sigue en la misma página).
	const PAGE_BREAK = "|";
	const PAUSE = "*";
	// Recuadro de cada diálogo: el MessageLabel de su escena, del que se leen el ancho, el tamaño de letra
	// y las líneas que se ven, para partir las líneas como el juego.
	const BOXES = config.boxes || {};
	const DEFAULT_BOX = { width: 418, fontSize: 24, maxLines: 2 };
	// La fuente es la del tema del juego (default_font).
	const THEME_PATH = "assets/ui/menu_theme.tres";
	const FONT_FAMILY = "AstroDialogFont";
	// Si no se puede cargar la fuente, cada carácter mide esto por tamaño de letra (Monogram es de ancho fijo).
	const FALLBACK_CHAR_WIDTH = 0.375;
	// La vista previa se pinta a este tamaño (el nativo de la fuente pixel), con el ancho a la misma escala.
	const PREVIEW_FONT_SIZE = 16;

	let header = [];
	let rows = []; // {key, cells: {es, en}} en el orden del archivo
	let container = null;
	let bodyEl = null;
	let query = "";
	let showAll = false;
	let savedNotice = false;
	let boxes = {}; // id de BOXES -> {width, fontSize, maxLines}
	let fontFace = null;
	let measureCtx = null;
	const widgets = []; // {row, lang, group, area, counter, cell}

	// --- CSV con posiciones: cada celda recuerda su trozo exacto del texto ---

	// Devuelve filas de celdas {value, start, end} (end exclusivo, comillas incluidas).
	function scanCsv(src) {
		const out = [];
		let i = 0;
		while (i < src.length) {
			const row = { cells: [] };
			while (true) {
				const cell = { start: i, value: "", end: i };
				if (src[i] === '"') {
					i++;
					while (i < src.length) {
						if (src[i] === '"' && src[i + 1] === '"') {
							cell.value += '"';
							i += 2;
						} else if (src[i] === '"') {
							i++;
							break;
						} else {
							cell.value += src[i++];
						}
					}
				} else {
					while (i < src.length && src[i] !== "," && src[i] !== "\n" && src[i] !== "\r") {
						cell.value += src[i++];
					}
				}
				cell.end = i;
				row.cells.push(cell);
				if (src[i] === ",") {
					i++;
					continue;
				}
				break;
			}
			if (src[i] === "\r" && src[i + 1] === "\n") {
				i += 2;
			} else if (src[i] === "\n" || src[i] === "\r") {
				i++;
			}
			out.push(row);
		}
		return out;
	}

	// Una celda lleva comillas solo si las necesita (coma, comilla o salto de línea).
	function quoteCell(value, lineEnd) {
		const v = value.replace(/\r\n|\r|\n/g, "\n");
		const body = v.replace(/\n/g, lineEnd);
		if (/[",\n]/.test(v)) {
			return '"' + body.replace(/"/g, '""') + '"';
		}
		return body;
	}

	// Cambia una celda de la fila de la clave dada, sin tocar nada más.
	function replaceCell(src, key, column, value) {
		const lineEnd = src.includes("\r\n") ? "\r\n" : "\n";
		const parsed = scanCsv(src);
		const row = parsed.find((r, idx) => idx > 0 && r.cells[0].value === key);
		if (!row || !row.cells[column]) {
			throw new Error(`No encuentro la clave ${key} en ${CSV_PATH}.`);
		}
		const cell = row.cells[column];
		return src.slice(0, cell.start) + quoteCell(value, lineEnd) + src.slice(cell.end);
	}

	// --- Carga ---

	async function load() {
		const text = await Project.readText(CSV_PATH);
		const parsed = scanCsv(text);
		header = parsed.length ? parsed[0].cells.map((c) => c.value) : [];
		if (!header.includes("es") || !header.includes("en")) {
			throw new Error(`${CSV_PATH} no tiene las columnas es y en.`);
		}
		rows = [];
		for (const r of parsed.slice(1)) {
			const key = r.cells[0].value;
			if (key === "") {
				continue;
			}
			const cells = {};
			for (const lang of LANGS) {
				const column = header.indexOf(lang);
				cells[lang] = r.cells[column] ? r.cells[column].value.replace(/\r\n|\r/g, "\n") : "";
			}
			rows.push({ key, cells });
		}
		await loadBoxes();
		if (Object.keys(BOXES).length > 0) {
			await loadFont();
		}
	}

	// Lee de cada escena el MessageLabel de su recuadro; si no está, vale el recuadro de siempre.
	async function loadBoxes() {
		boxes = {};
		const scenes = {};
		for (const [id, box] of Object.entries(BOXES)) {
			try {
				if (!(box.scene in scenes)) {
					scenes[box.scene] = await Project.readText(box.scene);
				}
				boxes[id] = parseLabel(scenes[box.scene], box.parent);
			} catch (e) {
				console.warn(`Diálogos: no puedo leer ${box.scene}, uso el recuadro de siempre.`, e);
				boxes[id] = { ...DEFAULT_BOX };
			}
		}
	}

	function parseLabel(src, parent) {
		const head = `[node name="MessageLabel" type="Label" parent="${parent}"]`;
		const start = src.indexOf(head);
		if (start < 0) {
			return { ...DEFAULT_BOX };
		}
		const end = src.indexOf("\n[", start + head.length);
		const block = src.slice(start, end < 0 ? src.length : end);
		const number = (re, fallback) => {
			const m = re.exec(block);
			return m ? parseFloat(m[1]) : fallback;
		};
		return {
			width: number(/^custom_minimum_size = Vector2\(([\d.]+),/m, DEFAULT_BOX.width),
			fontSize: number(/^theme_override_font_sizes\/font_size = (\d+)/m, DEFAULT_BOX.fontSize),
			maxLines: number(/^max_lines_visible = (\d+)/m, DEFAULT_BOX.maxLines),
		};
	}

	// Carga la fuente del tema del juego para medir y para la vista previa.
	async function loadFont() {
		if (fontFace) {
			document.fonts.delete(fontFace);
			fontFace = null;
		}
		try {
			const theme = await Project.readText(THEME_PATH);
			const id = /^default_font = ExtResource\("([^"]+)"\)/m.exec(theme)[1];
			const path = new RegExp(`^\\[ext_resource [^\\n]*path="res://([^"]+)" id="${id}"`, "m").exec(theme)[1];
			const face = new FontFace(FONT_FAMILY, await (await Project.readBlob(path)).arrayBuffer());
			await face.load();
			document.fonts.add(face);
			fontFace = face;
		} catch (e) {
			console.warn("Diálogos: sin la fuente del juego, mido por caracteres.", e);
		}
	}

	// --- Referencias editables (una por clave e idioma) ---

	function refFor(row, lang) {
		const column = header.indexOf(lang);
		return {
			path: CSV_PATH,
			sub: "csv",
			key: `${row.key}|${lang}`,
			type: "string",
			read: () => row.cells[lang],
			write: (src, value) => replaceCell(src, row.key, column, value),
		};
	}

	// Referencia editable al texto de una clave, para otras pestañas (null si la clave no está en el CSV).
	function textRef(key, lang) {
		const row = rows.find((r) => r.key === key);
		return row ? refFor(row, lang) : null;
	}

	// --- Agrupar ---

	function trailingNumber(key) {
		const m = /_(\d+)$/.exec(key);
		return m ? parseInt(m[1], 10) : null;
	}

	function buildGroups() {
		const groups = GROUPS.map((g) => ({ ...g, rows: [] }));
		const others = { id: "others", label: "Resto de claves", rows: [], extra: true };
		for (const row of rows) {
			const group = groups.find((g) => g.test(row.key));
			(group || others).rows.push(row);
		}
		for (const g of groups) {
			// En el orden de sus números si todas lo llevan; si no, el del archivo (que es el del tutorial).
			if (g.rows.length > 1 && g.rows.every((r) => trailingNumber(r.key) !== null)) {
				g.rows.sort((a, b) => trailingNumber(a.key) - trailingNumber(b.key));
			}
		}
		return [...groups, others];
	}

	// --- Páginas como las enseña el juego ---

	function textWidth(text, fontSize) {
		if (!fontFace) {
			return text.length * fontSize * FALLBACK_CHAR_WIDTH;
		}
		measureCtx = measureCtx || document.createElement("canvas").getContext("2d");
		measureCtx.font = `${fontSize}px ${FONT_FAMILY}`;
		return measureCtx.measureText(text).width;
	}

	// Páginas de un texto como las arma DialogText.gd: los trozos entre pausas, sin espacios a los lados,
	// van unidos por un espacio; `pauses` dice dónde acaba cada trozo que lleva pausa detrás.
	function splitPages(value) {
		const pages = [];
		for (const pageText of value.split(PAGE_BREAK)) {
			const parts = pageText.split(PAUSE).map((p) => p.trim()).filter((p) => p !== "");
			if (parts.length === 0) {
				continue;
			}
			const pauses = [];
			let length = -1;
			for (const part of parts.slice(0, -1)) {
				length += part.length + 1;
				pauses.push(length);
			}
			pages.push({ text: parts.join(" "), pauses });
		}
		return pages;
	}

	// Líneas como las parte el Label del juego: por los saltos de línea y por los espacios, tantas palabras
	// como quepan en el ancho contando el espacio de detrás (Godot lo cuenta: si con él no cabe, la palabra
	// baja). Una palabra que no cabe sola va sola. Cada línea sabe dónde empieza en el texto de la página.
	function wrap(text, box) {
		const lines = [];
		let pos = 0;
		for (const paragraph of text.split("\n")) {
			const words = paragraph.split(" ");
			let current = null;
			let start = pos;
			words.forEach((word, i) => {
				const joined = current === null ? word : `${current} ${word}`;
				const needed = i < words.length - 1 ? `${joined} ` : joined;
				if (current === null) {
					current = word;
					start = pos;
				} else if (textWidth(needed, box.fontSize) <= box.width) {
					current = joined;
				} else {
					lines.push({ text: current, start });
					current = word;
					start = pos;
				}
				pos += word.length + 1;
			});
			lines.push({ text: current, start });
		}
		return lines;
	}

	// Páginas de un texto en el recuadro `box`, con sus líneas; `over` si no caben en él.
	function layoutPages(value, box) {
		return splitPages(value).map((page) => {
			const lines = wrap(page.text, box);
			return { ...page, lines, over: lines.length > box.maxLines };
		});
	}

	function boxFor(group) {
		return group.box ? boxes[group.box] || DEFAULT_BOX : null;
	}

	// --- Pintar ---

	function matches(row) {
		if (query === "") {
			return true;
		}
		const q = query.toLowerCase();
		const value = (lang) => Project.value(refFor(row, lang)).toLowerCase();
		return row.key.toLowerCase().includes(q) || value("es").includes(q) || value("en").includes(q);
	}

	// Contador bajo cada texto: caracteres, páginas y pausas, y aviso si alguna página no cabe.
	function counterText(group, row, lang) {
		const value = Project.value(refFor(row, lang));
		const box = boxFor(group);
		if (!box) {
			return `${value.length} car.`;
		}
		const pages = layoutPages(value, box);
		const pauses = pages.reduce((n, p) => n + p.pauses.length, 0);
		const parts = [`${value.length} car.`, pages.length === 1 ? "1 página" : `${pages.length} páginas`];
		if (pauses > 0) {
			parts.push(pauses === 1 ? "1 pausa" : `${pauses} pausas`);
		}
		const over = pages.map((p, i) => (p.over ? i + 1 : 0)).filter((n) => n > 0);
		let text = parts.join(" · ");
		if (over.length > 0) {
			text += ` ⚠ no cabe en el recuadro: ${over.length === 1 ? "página" : "páginas"} ${over.join(", ")} (más de ${box.maxLines} líneas)`;
		}
		return text;
	}

	// Cómo queda en el recuadro del juego: una caja por página con sus líneas; la pausa, una flecha ámbar
	// donde NOVA para; en rojo, las líneas que ya no se ven.
	function buildPreview(group, value) {
		const box = boxFor(group);
		const preview = document.createElement("div");
		preview.className = "dialog-preview";
		if (!box) {
			return preview;
		}
		const scale = PREVIEW_FONT_SIZE / box.fontSize;
		layoutPages(value, box).forEach((page, i) => {
			const pageRow = document.createElement("div");
			pageRow.className = "dialog-page-row";
			const number = document.createElement("span");
			number.className = "dialog-page-number";
			number.textContent = `${i + 1}`;
			number.title = `Página ${i + 1}`;
			const pageEl = document.createElement("div");
			pageEl.className = "dialog-page";
			pageEl.classList.toggle("over", page.over);
			pageEl.style.width = `${Math.round(box.width * scale)}px`;
			pageEl.style.minHeight = `${box.maxLines * PREVIEW_FONT_SIZE}px`;
			pageEl.style.fontFamily = fontFace ? FONT_FAMILY : "monospace";
			pageEl.style.fontSize = `${PREVIEW_FONT_SIZE}px`;
			page.lines.forEach((line, n) => {
				const lineEl = document.createElement("div");
				lineEl.className = "dialog-line";
				lineEl.classList.toggle("over", n >= box.maxLines);
				let from = 0;
				for (const at of page.pauses) {
					const offset = at - line.start;
					if (offset < 0 || offset > line.text.length) {
						continue;
					}
					lineEl.append(line.text.slice(from, offset));
					const mark = document.createElement("span");
					mark.className = "dialog-pause";
					mark.textContent = "▼";
					mark.title = "Pausa: NOVA para aquí con la flecha y, tras el clic, sigue en la misma página";
					lineEl.append(mark);
					from = offset;
				}
				lineEl.append(line.text.slice(from));
				pageEl.appendChild(lineEl);
			});
			pageRow.append(number, pageEl);
			preview.appendChild(pageRow);
		});
		return preview;
	}

	function buildToolbar() {
		const bar = document.createElement("div");
		bar.className = "dialogs-toolbar";
		const search = document.createElement("input");
		search.type = "search";
		search.placeholder = "Buscar por clave o texto…";
		search.value = query;
		search.addEventListener("input", () => {
			query = search.value;
			renderBody();
		});
		const label = document.createElement("label");
		const toggle = document.createElement("input");
		toggle.type = "checkbox";
		toggle.checked = showAll;
		toggle.addEventListener("change", () => {
			showAll = toggle.checked;
			renderBody();
		});
		label.append(toggle, " Todos los textos");
		bar.append(search, label);
		return bar;
	}

	function render(panel) {
		container = panel || container;
		container.innerHTML = "";
		const note = document.createElement("p");
		note.className = "dialogs-notice";
		note.id = `${config.id}-notice`;
		const hint = document.createElement("p");
		hint.className = "hint-line";
		hint.textContent = config.hint(PAGE_BREAK, PAUSE);
		bodyEl = document.createElement("div");
		container.append(note, hint, buildToolbar(), bodyEl);
		renderBody();
		updateNotice();
	}

	function renderBody() {
		bodyEl.innerHTML = "";
		widgets.length = 0;
		let shown = 0;
		for (const group of buildGroups()) {
			if (group.extra && !showAll) {
				continue;
			}
			const visible = group.rows.filter(matches);
			if (visible.length === 0) {
				continue;
			}
			const section = document.createElement("section");
			section.className = "dialog-group";
			const h = document.createElement("h3");
			h.textContent = `${group.label} · ${visible.length}`;
			section.appendChild(h);
			for (const row of visible) {
				section.appendChild(buildRow(group, row));
				shown++;
			}
			bodyEl.appendChild(section);
		}
		if (shown === 0) {
			const empty = document.createElement("p");
			empty.className = "placeholder";
			empty.textContent = query ? "Ningún texto coincide con la búsqueda (prueba «Todos los textos»)." : "No hay textos.";
			bodyEl.appendChild(empty);
		}
	}

	function buildRow(group, row) {
		const wrap = document.createElement("div");
		wrap.className = "dialog-row";
		const key = document.createElement("div");
		key.className = "dialog-key";
		key.textContent = row.key;
		wrap.appendChild(key);
		for (const lang of LANGS) {
			const cell = document.createElement("div");
			cell.className = "dialog-cell";
			const area = document.createElement("textarea");
			const value = Project.value(refFor(row, lang));
			area.rows = Math.max(2, Math.min(8, Math.ceil(value.length / 48) + value.split("\n").length - 1));
			area.value = value;
			area.title = `${row.key} (${lang})`;
			const counter = document.createElement("div");
			counter.className = "dialog-counter";
			const preview = document.createElement("div");
			cell.append(area, counter, preview);
			wrap.appendChild(cell);
			area.addEventListener("input", () => {
				Project.setValue(refFor(row, lang), area.value);
			});
			const widget = { row, lang, group, area, counter, preview, cell };
			widgets.push(widget);
			paintWidget(widget);
		}
		return wrap;
	}

	function paintWidget(w) {
		const r = refFor(w.row, w.lang);
		w.cell.classList.toggle("changed", Project.isEdited(r));
		const text = counterText(w.group, w.row, w.lang);
		w.counter.textContent = text;
		w.counter.classList.toggle("long", text.includes("⚠"));
		const preview = buildPreview(w.group, Project.value(r));
		w.preview.replaceWith(preview);
		w.preview = preview;
		// Tras descartar, el textarea vuelve al valor original (sin pisar lo que se está escribiendo).
		if (document.activeElement !== w.area && w.area.value !== Project.value(r)) {
			w.area.value = Project.value(r);
		}
	}

	function refresh() {
		for (const w of widgets) {
			paintWidget(w);
		}
		updateNotice();
	}

	function updateNotice() {
		const el = document.getElementById(`${config.id}-notice`);
		if (!el) {
			return;
		}
		el.hidden = true;
		if (Project.pendingPaths.includes(CSV_PATH)) {
			el.textContent = "Cambios sin guardar en textos.csv.";
			el.hidden = false;
		} else if (savedNotice) {
			el.textContent = "Guardado. El juego aún usa los textos viejos: hay que reimportar textos.csv para regenerar los .translation (abre el editor de Godot una vez, o ejecuta «Godot --headless --import --path .» en la carpeta del juego).";
			el.hidden = false;
		}
	}

	// Tras guardar el CSV se vuelve a leer y se avisa de que hay que reimportar.
	async function onSaved(paths) {
		if (paths.includes(CSV_PATH)) {
			await load();
			savedNotice = true;
			if (container) {
				render();
			}
		}
	}

	return { id: config.id, label: config.label, load, render, refresh, onSaved, replaceCell, scanCsv, textRef, splitPages, wrap };
}

const RELOAD_HINT = "El juego lee los .translation que Godot genera al importar textos.csv: tras guardar hay que reimportar (ver docs/CLAUDE-CODE.md).";

// Diálogos de NOVA (llamada y tutoriales), con su vista previa en el recuadro del juego.
const DialogsTab = createTextsTab({
	id: "dialogs",
	label: "Diálogos",
	groups: [
		{ id: "intro", label: "Llamada de NOVA (INTRO_CALL)", box: "intro", test: (k) => k.startsWith("INTRO_CALL") },
		{ id: "station", label: "Tutorial: estación (TUTORIAL_STATION*)", box: "tutorial", test: (k) => k.startsWith("TUTORIAL_STATION") },
		{ id: "upgrade", label: "Tutorial: mejora (TUTORIAL_UPGRADE_*)", box: "tutorial", test: (k) => k.startsWith("TUTORIAL_UPGRADE_") },
		{ id: "powers", label: "Tutorial: poderes (TUTORIAL_POWERS_*)", box: "tutorial", test: (k) => k.startsWith("TUTORIAL_POWERS_") },
		{ id: "tutorial", label: "Tutorial del nivel de emergencia (TUTORIAL_*)", box: "tutorial", test: (k) => k.startsWith("TUTORIAL_") && k !== "TUTORIAL_SKIP" },
		{ id: "office", label: "Tutorial de la oficina (OFFICE_TUTORIAL_*)", box: "office", test: (k) => k.startsWith("OFFICE_TUTORIAL_") },
	],
	boxes: {
		intro: { scene: "scenes/MainMenu.tscn", parent: "IntroDialog/Box/Margin/Row/Column" },
		tutorial: { scene: "scenes/level_ui/TutorialHints.tscn", parent: "Box/Margin/Row/Column" },
		office: { scene: "scenes/MainMenu.tscn", parent: "OfficeTutorial/Box/Margin/Row/Column" },
	},
	hint: (pageBreak, pause) => `Marcas: «${pageBreak}» salto de página (tras el clic, borra y empieza otra); «${pause}» pausa (NOVA para con la flecha y, tras el clic, sigue en la misma página). Solo cortan las marcas: debajo de cada texto se ve cómo queda en el recuadro del juego, página a página, y ⚠ avisa si una página no cabe. ${RELOAD_HINT}`,
});

// Textos descriptivos del juego (fichas de torretas y naves, habilidades, logros, sectores, subtítulos del título). Sin recuadro
// que medir: solo el contador de caracteres. Los textos de interfaz y los diálogos de NOVA no entran.
const TextsTab = createTextsTab({
	id: "texts",
	label: "Textos",
	groups: [
		{ id: "turrets", label: "Torretas (TURRET_*_NAME / _DESC)", test: (k) => /^TURRET_.+_(NAME|DESC)$/.test(k) },
		{ id: "enemies", label: "Naves (ENEMY_*_NAME / _DESC)", test: (k) => /^ENEMY_.+_(NAME|DESC)$/.test(k) },
		{ id: "abilities", label: "Habilidades de las naves (ABILITY_*)", test: (k) => k.startsWith("ABILITY_") },
		{ id: "achievements", label: "Logros (ACH_*)", test: (k) => k.startsWith("ACH_") },
		{ id: "sectors", label: "Sectores (SECTOR_*_NAME)", test: (k) => /^SECTOR_.+_NAME$/.test(k) },
		{ id: "subtitles", label: "Subtítulos del título (TITLE_SUBTITLE_*)", test: (k) => k.startsWith("TITLE_SUBTITLE_") },
	],
	hint: () => `Nombres y descripciones del juego, en español e inglés. Los textos de interfaz (botones, cabeceras, HUD…) y los diálogos de NOVA no salen aquí: los de NOVA están en Diálogos y el resto, en «Todos los textos». ${RELOAD_HINT}`,
});

if (typeof module !== "undefined") {
	module.exports = DialogsTab;
	module.exports.TextsTab = TextsTab;
}

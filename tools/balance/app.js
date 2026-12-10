// Arranque del panel: pestañas, abrir proyecto, guardar y descartar.
// Servido por abrir-panel.ps1 (http:// con ?token=), carga solo la carpeta del servidor; abierto a mano
// (file://), se elige la carpeta con «Abrir proyecto».
"use strict";

const BalanceApp = (() => {
	// Las pestañas sin load/render salen como "Pendiente" (las hacen otros tickets).
	const TABS = [
		TurretsTab,
		EnemiesTab,
		LevelsTab,
		DialogsTab,
		TextsTab,
		SpritesTab,
	];

	// Cada 30 s el panel servido avisa al servidor: sin avisos, se para solo a los 3 min (al cerrar el panel).
	const PING_MS = 30 * 1000;

	// Cómo se vuelve a abrir el proyecto con «Recargar» (null si aún no hay ninguno).
	let opener = null;
	const serverToken = location.protocol.startsWith("http") ? new URLSearchParams(location.search).get("token") : null;
	let activeTab = TABS[0].id;
	const el = {};

	function init() {
		for (const id of ["open-button", "reload-button", "save-button", "discard-button", "status", "tab-bar", "tab-content", "unsupported"]) {
			el[id] = document.getElementById(id);
		}
		buildTabs();
		if (serverToken) {
			el["open-button"].hidden = true;
		} else if (!("showDirectoryPicker" in window)) {
			el.unsupported.hidden = false;
			el["open-button"].disabled = true;
		}
		el["open-button"].addEventListener("click", openProject);
		el["reload-button"].addEventListener("click", reload);
		el["save-button"].addEventListener("click", save);
		el["discard-button"].addEventListener("click", discard);
		Project.onChange(onProjectChange);
		Project.onSaved(async (paths) => {
			for (const tab of TABS) {
				if (tab.onSaved) {
					await tab.onSaved(paths);
				}
			}
		});
		window.addEventListener("beforeunload", (e) => {
			if (Project.pendingCount > 0) {
				e.preventDefault();
				e.returnValue = "";
			}
		});
		updateButtons();
		if (serverToken) {
			loadProject(() => Project.openServer(serverToken));
			window.setInterval(ping, PING_MS);
			// Al volver a la pestaña, avisa ya: si el servidor se paró mientras estaba congelada, se ve al momento.
			document.addEventListener("visibilitychange", () => {
				if (!document.hidden) {
					ping();
				}
			});
		}
	}

	async function ping() {
		try {
			await Project.ping();
		} catch (e) {
			setStatus(e.message || String(e), "error");
		}
	}

	function buildTabs() {
		for (const tab of TABS) {
			const button = document.createElement("button");
			button.className = "tab";
			button.textContent = tab.label;
			button.dataset.tab = tab.id;
			button.addEventListener("click", () => selectTab(tab.id));
			el["tab-bar"].appendChild(button);

			const panel = document.createElement("section");
			panel.className = "tab-panel";
			panel.id = `tab-${tab.id}`;
			panel.innerHTML = tab.render ? `<p class="placeholder">${serverToken ? "Cargando el proyecto…" : "Pulsa «Abrir proyecto» y elige la carpeta del juego."}</p>` : '<p class="placeholder">Pendiente.</p>';
			el["tab-content"].appendChild(panel);
		}
		selectTab(activeTab);
	}

	function selectTab(id) {
		activeTab = id;
		for (const button of el["tab-bar"].children) {
			button.classList.toggle("active", button.dataset.tab === id);
		}
		for (const panel of el["tab-content"].children) {
			panel.hidden = panel.id !== `tab-${id}`;
		}
	}

	function setStatus(text, kind) {
		el.status.textContent = text;
		el.status.title = text;
		el.status.className = kind || "";
	}

	function confirmDiscard() {
		return Project.pendingCount === 0 || window.confirm(`Hay ${Project.pendingCount} cambios sin guardar. ¿Descartarlos?`);
	}

	async function openProject() {
		if (!confirmDiscard()) {
			return;
		}
		let picked;
		try {
			picked = await window.showDirectoryPicker({ id: "astro-artillery", mode: "readwrite" });
		} catch (e) {
			// El usuario ha cerrado el selector.
			return;
		}
		await loadProject(() => Project.openWithHandle(picked));
	}

	async function reload() {
		if (opener && confirmDiscard()) {
			await loadProject(opener);
		}
	}

	// open() abre la carpeta en Project; si sale bien, «Recargar» la vuelve a abrir igual.
	async function loadProject(open) {
		setStatus("Cargando…");
		try {
			await open();
			opener = open;
			for (const tab of TABS) {
				if (tab.load) {
					await tab.load();
				}
			}
			for (const tab of TABS) {
				if (tab.render) {
					tab.render(document.getElementById(`tab-${tab.id}`));
				}
			}
			setStatus(`Proyecto cargado: ${Project.rootName}`, "ok");
		} catch (e) {
			console.error(e);
			setStatus(e.message || String(e), "error");
		}
		updateButtons();
	}

	// Devuelve true si se ha guardado todo.
	async function save() {
		const paths = Project.pendingPaths;
		setStatus("Guardando…");
		try {
			const saved = await Project.save();
			const reimport = saved.includes("translations/textos.csv") ? " · Reimporta textos.csv (abre el editor de Godot una vez o «Godot --headless --import --path .») o el juego seguirá con los textos viejos." : "";
			setStatus(`Guardado en ${saved.length} archivo(s): ${saved.join(", ")}${reimport}`, "ok");
			return true;
		} catch (e) {
			console.error(e);
			setStatus(`Error al guardar (${paths.join(", ")}): ${e.message || e}`, "error");
			return false;
		}
	}

	function discard() {
		if (Project.pendingCount > 0 && window.confirm(`¿Descartar ${Project.pendingCount} cambios?`)) {
			Project.discard();
			setStatus("Cambios descartados.");
		}
	}

	function onProjectChange() {
		for (const tab of TABS) {
			if (tab.refresh) {
				tab.refresh();
			}
		}
		updateButtons();
	}

	function updateButtons() {
		const pending = Project.pendingCount;
		el["save-button"].disabled = pending === 0;
		el["discard-button"].disabled = pending === 0;
		el["reload-button"].disabled = !Project.isOpen;
		el["save-button"].textContent = pending > 0 ? `Guardar (${pending})` : "Guardar";
	}

	return { init, save, setStatus };
})();

document.addEventListener("DOMContentLoaded", BalanceApp.init);

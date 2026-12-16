# Abre el panel de balanceo ya cargado con el proyecto de la carpeta donde vive (la principal o el worktree
# de un ticket): arranca un servidor local mínimo (HttpListener, solo localhost, sin instalar nada) en un
# puerto libre y abre el panel en el navegador. Se lanza con doble clic en abrir-panel.cmd, que lo deja
# en segundo plano, sin ventana.
# - Sirve los archivos del panel (tools/balance/) y una API para leer, escribir, listar y borrar archivos
#   solo dentro de la carpeta del proyecto (nunca en .git). La API pide el token aleatorio que lleva la
#   dirección del panel, así que otras páginas no pueden usarla.
# - Se cierra solo IDLE_MINUTES después de cerrar la última pestaña del panel (cada pestaña se apunta al
#   abrirse y avisa al cerrarse). Mientras quede alguna abierta no se para, aunque el navegador la duerma y
#   deje de hacer peticiones. Si el navegador muere sin avisar, se para tras LOST_HOURS sin peticiones. El
#   tiempo con el PC suspendido no cuenta.
# - -Detach: lo relanza oculto y desacoplado, espera a que escuche y escribe «PANEL OK <dirección>» (lo usan
#   abrir-panel.cmd y Claude). -Popup: los errores salen además en una ventana de aviso (abrir-panel.cmd).
param(
	[switch]$Detach,
	[switch]$Popup,
	[switch]$NoBrowser,
	[string]$ReadyFile = ""
)

$ErrorActionPreference = "Stop"

# Error al arrancar: con doble clic no hay consola a la vista, así que se avisa también con un mensaje.
function Stop-WithError([string]$text) {
	Write-Output "ERROR: $text"
	if ($Popup) {
		Add-Type -AssemblyName System.Windows.Forms
		[System.Windows.Forms.MessageBox]::Show($text, "Astro Artillery · Panel de balanceo", "OK", "Warning") | Out-Null
	}
	exit 1
}

$IDLE_MINUTES = 3
$LOST_HOURS = 24
$PANEL_ROOT = $PSScriptRoot
$PROJECT_ROOT = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path.TrimEnd('\')
$PROJECT_NAME = Split-Path -Leaf $PROJECT_ROOT

if (-not (Test-Path (Join-Path $PROJECT_ROOT "project.godot"))) {
	Stop-WithError "$PROJECT_ROOT no tiene project.godot"
}

# --- Relanzar oculto y desacoplado (ni el doble clic ni la terminal de Claude se quedan con el servidor) ---

if ($Detach) {
	$ready = Join-Path ([IO.Path]::GetTempPath()) "astro-panel-$([guid]::NewGuid().ToString('N')).txt"
	$commandLine = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -ReadyFile `"$ready`""
	if ($NoBrowser) { $commandLine += " -NoBrowser" }
	# Sin ventana (SW_HIDE = 0).
	$startup = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ ShowWindow = [uint16]0 }
	$result = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{
		CommandLine = $commandLine
		CurrentDirectory = $PROJECT_ROOT
		ProcessStartupInformation = $startup
	}
	if ($result.ReturnValue -ne 0) {
		Stop-WithError "no se pudo lanzar el servidor (código $($result.ReturnValue))"
	}
	for ($i = 0; $i -lt 200 -and -not (Test-Path $ready); $i++) { Start-Sleep -Milliseconds 100 }
	if (-not (Test-Path $ready)) {
		Stop-WithError "el servidor no ha arrancado"
	}
	$url = (Get-Content -Raw $ready).Trim()
	Remove-Item $ready
	Write-Output "PANEL OK $url"
	exit 0
}

# --- Servidor ---
# En C# (se compila al arrancar con Add-Type, sin instalar nada): el panel hace cientos de peticiones al
# cargar y PowerShell las atendería despacio y de una en una. Atiende cada petición en el ThreadPool.
# - GET  /api/info[?tab=id]       -> {"name": carpeta}; con tab, apunta esa pestaña como abierta
# - POST /api/bye?tab=id          -> esa pestaña se ha cerrado
# - GET  /api/list?dir=a/b        -> [{"name", "kind": "file" | "directory"}]
# - GET  /api/exists?path=a/b.c   -> {"exists": bool}
# - GET | PUT (create=1) | DELETE /api/file?path=a/b.c
# - Lo demás: archivos del panel (tools/balance/), "/" es index.html.
$SERVER_SOURCE = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Threading;

public class PanelServer {
	static readonly char[] BadChars = { '\\', ':', '*', '?', '"', '<', '>', '|' };
	static readonly Dictionary<string, string> StaticTypes = new Dictionary<string, string> {
		{ ".html", "text/html; charset=utf-8" },
		{ ".js", "text/javascript; charset=utf-8" },
		{ ".css", "text/css; charset=utf-8" },
		{ ".png", "image/png" },
		{ ".svg", "image/svg+xml" },
		{ ".ico", "image/x-icon" },
	};

	readonly HttpListener listener;
	readonly string projectRoot;
	readonly string panelRoot;
	readonly string token;
	// Pestañas del panel abiertas, y las que ya se cerraron (un aviso suyo que llegue tarde no las reabre).
	readonly HashSet<string> tabs = new HashSet<string>();
	readonly HashSet<string> closedTabs = new HashSet<string>();

	public PanelServer(HttpListener listener, string projectRoot, string panelRoot, string token) {
		this.listener = listener;
		this.projectRoot = projectRoot.TrimEnd('\\');
		this.panelRoot = panelRoot.TrimEnd('\\');
		this.token = token;
	}

	// Atiende peticiones hasta pasar idleSeconds sin ninguna y sin pestañas abiertas (o lostSeconds, si queda
	// alguna apuntada). Cuenta las esperas de 1 s, no el reloj: suspender el PC no lo para.
	public void Run(int idleSeconds, int lostSeconds) {
		while (true) {
			IAsyncResult pending = listener.BeginGetContext(null, null);
			int silence = 0;
			while (!pending.AsyncWaitHandle.WaitOne(1000)) {
				silence++;
				if (silence >= (HasTabs() ? lostSeconds : idleSeconds)) {
					return;
				}
			}
			HttpListenerContext context = listener.EndGetContext(pending);
			ThreadPool.QueueUserWorkItem(_ => Handle(context));
		}
	}

	bool HasTabs() {
		lock (tabs) {
			return tabs.Count > 0;
		}
	}

	void OpenTab(string tab) {
		lock (tabs) {
			if (tab != "" && !closedTabs.Contains(tab)) {
				tabs.Add(tab);
			}
		}
	}

	void CloseTab(string tab) {
		lock (tabs) {
			tabs.Remove(tab);
			closedTabs.Add(tab);
		}
	}

	void Handle(HttpListenerContext context) {
		try {
			string path = context.Request.Url.AbsolutePath;
			if (path.StartsWith("/api/")) {
				// Cabecera propia: otra página no puede mandarla sin permiso CORS, que el servidor nunca da.
				if (context.Request.Headers["X-Panel-Token"] != token) {
					SendText(context, 403, "Token no v\u00e1lido");
					return;
				}
				HandleApi(context, path.Substring(5));
				return;
			}
			if (context.Request.HttpMethod != "GET") {
				SendText(context, 405, "M\u00e9todo no permitido");
				return;
			}
			string full = ResolveStatic(path);
			if (full == null || !File.Exists(full)) {
				SendText(context, 404, "No existe " + path);
				return;
			}
			SendBytes(context, 200, File.ReadAllBytes(full), StaticTypes[Path.GetExtension(full).ToLowerInvariant()]);
		} catch (Exception e) {
			Console.WriteLine("Error en " + context.Request.HttpMethod + " " + context.Request.Url.PathAndQuery + ": " + e.Message);
			try {
				SendText(context, 500, e.Message);
			} catch (Exception) {
			}
		}
	}

	void HandleApi(HttpListenerContext context, string route) {
		string method = context.Request.HttpMethod;
		Dictionary<string, string> query = ParseQuery(context.Request.Url.Query);
		if (route == "info" && method == "GET") {
			OpenTab(Get(query, "tab"));
			SendJson(context, "{\"name\":" + Json(Path.GetFileName(projectRoot)) + "}");
			return;
		}
		if (route == "bye" && method == "POST") {
			CloseTab(Get(query, "tab"));
			SendText(context, 200, "ok");
			return;
		}
		if (route == "list" && method == "GET") {
			string dir = Resolve(Get(query, "dir"), true);
			if (dir == null) {
				SendText(context, 400, "Carpeta no permitida: " + Get(query, "dir"));
				return;
			}
			if (!Directory.Exists(dir)) {
				SendText(context, 404, "No existe la carpeta " + Get(query, "dir"));
				return;
			}
			List<string> entries = new List<string>();
			foreach (string sub in Directory.GetDirectories(dir)) {
				entries.Add("{\"name\":" + Json(Path.GetFileName(sub)) + ",\"kind\":\"directory\"}");
			}
			foreach (string file in Directory.GetFiles(dir)) {
				entries.Add("{\"name\":" + Json(Path.GetFileName(file)) + ",\"kind\":\"file\"}");
			}
			SendJson(context, "[" + string.Join(",", entries) + "]");
			return;
		}
		if (route != "exists" && route != "file") {
			SendText(context, 404, "No existe /api/" + route);
			return;
		}
		string rel = Get(query, "path");
		string full = Resolve(rel, false);
		if (full == null) {
			SendText(context, 400, "Ruta no permitida: " + rel);
			return;
		}
		bool exists = File.Exists(full);
		if (route == "exists" && method == "GET") {
			// Siempre 200 (un 404 sale como error en la consola del navegador).
			SendJson(context, exists ? "{\"exists\":true}" : "{\"exists\":false}");
			return;
		}
		if (method == "GET") {
			if (!exists) {
				SendText(context, 404, "No existe " + rel);
				return;
			}
			SendBytes(context, 200, File.ReadAllBytes(full), "application/octet-stream");
		} else if (method == "PUT") {
			// Como getFileHandle: sin create=1 solo se escribe un archivo que ya existe, y la carpeta tiene que existir.
			if (!exists && Get(query, "create") != "1") {
				SendText(context, 404, "No existe " + rel);
				return;
			}
			if (!Directory.Exists(Path.GetDirectoryName(full))) {
				SendText(context, 404, "No existe la carpeta de " + rel);
				return;
			}
			using (MemoryStream buffer = new MemoryStream()) {
				context.Request.InputStream.CopyTo(buffer);
				File.WriteAllBytes(full, buffer.ToArray());
			}
			SendText(context, 200, "ok");
		} else if (method == "DELETE") {
			if (!exists) {
				SendText(context, 404, "No existe " + rel);
				return;
			}
			File.Delete(full);
			SendText(context, 200, "ok");
		} else {
			SendText(context, 405, "M\u00e9todo no permitido: " + method);
		}
	}

	// Ruta absoluta dentro de la carpeta del proyecto a partir de una relativa con "/", o null si se sale,
	// entra en .git o trae caracteres raros. Con allowRoot, "" es la carpeta del proyecto.
	string Resolve(string rel, bool allowRoot) {
		if (rel == "") {
			return allowRoot ? projectRoot : null;
		}
		string[] parts = SafeParts(rel);
		if (parts == null || string.Equals(parts[0], ".git", StringComparison.OrdinalIgnoreCase)) {
			return null;
		}
		return Inside(projectRoot, rel);
	}

	// Archivo del panel que pide la dirección ("/" es index.html), o null.
	string ResolveStatic(string urlPath) {
		string rel = Uri.UnescapeDataString(urlPath).TrimStart('/');
		if (rel == "") {
			rel = "index.html";
		}
		if (SafeParts(rel) == null) {
			return null;
		}
		string full = Inside(panelRoot, rel);
		return full != null && StaticTypes.ContainsKey(Path.GetExtension(full).ToLowerInvariant()) ? full : null;
	}

	static string[] SafeParts(string rel) {
		if (rel.StartsWith("/") || rel.IndexOfAny(BadChars) >= 0) {
			return null;
		}
		foreach (char c in rel) {
			if (c < ' ') {
				return null;
			}
		}
		string[] parts = rel.Split('/');
		foreach (string part in parts) {
			if (part == "" || part == "." || part == "..") {
				return null;
			}
		}
		return parts;
	}

	static string Inside(string root, string rel) {
		string full = Path.GetFullPath(Path.Combine(root, rel.Replace('/', '\\')));
		return full.StartsWith(root + "\\", StringComparison.OrdinalIgnoreCase) ? full : null;
	}

	// Parámetros de la dirección decodificados como UTF-8 (QueryString de HttpListener no lo garantiza).
	static Dictionary<string, string> ParseQuery(string raw) {
		Dictionary<string, string> query = new Dictionary<string, string>();
		foreach (string pair in raw.TrimStart('?').Split('&')) {
			if (pair == "") {
				continue;
			}
			string[] kv = pair.Split(new char[] { '=' }, 2);
			query[Uri.UnescapeDataString(kv[0])] = kv.Length == 2 ? Uri.UnescapeDataString(kv[1].Replace('+', ' ')) : "";
		}
		return query;
	}

	static string Get(Dictionary<string, string> query, string key) {
		string value;
		return query.TryGetValue(key, out value) ? value : "";
	}

	static string Json(string text) {
		StringBuilder sb = new StringBuilder("\"");
		foreach (char c in text) {
			if (c == '"' || c == '\\') {
				sb.Append('\\').Append(c);
			} else if (c < ' ') {
				sb.Append("\\u").Append(((int)c).ToString("x4"));
			} else {
				sb.Append(c);
			}
		}
		return sb.Append('"').ToString();
	}

	static void SendBytes(HttpListenerContext context, int status, byte[] bytes, string type) {
		HttpListenerResponse response = context.Response;
		response.StatusCode = status;
		response.ContentType = type;
		response.Headers["Cache-Control"] = "no-store";
		response.ContentLength64 = bytes.Length;
		response.OutputStream.Write(bytes, 0, bytes.Length);
		response.OutputStream.Close();
	}

	static void SendText(HttpListenerContext context, int status, string text) {
		SendBytes(context, status, Encoding.UTF8.GetBytes(text), "text/plain; charset=utf-8");
	}

	static void SendJson(HttpListenerContext context, string json) {
		SendBytes(context, 200, Encoding.UTF8.GetBytes(json), "application/json; charset=utf-8");
	}
}
'@

# --- Arranque ---

Add-Type -TypeDefinition $SERVER_SOURCE

# Puerto libre: lo da el sistema; si alguien lo coge entre medias, se prueba otro.
$listener = $null
for ($attempt = 0; $attempt -lt 10 -and -not $listener; $attempt++) {
	$probe = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0)
	$probe.Start()
	$port = $probe.LocalEndpoint.Port
	$probe.Stop()
	$candidate = New-Object Net.HttpListener
	# Solo localhost: HttpListener rechaza cualquier otro Host y no escucha fuera del equipo.
	$candidate.Prefixes.Add("http://localhost:$port/")
	try {
		$candidate.Start()
		$listener = $candidate
	} catch {
		$candidate.Close()
	}
}
if (-not $listener) {
	Stop-WithError "no se encuentra un puerto libre"
}

$token = [guid]::NewGuid().ToString("N")
$url = "http://localhost:$port/?token=$token"
if ($ReadyFile) { Set-Content -Path $ReadyFile -Value $url -Encoding UTF8 }
if (-not $NoBrowser) { Start-Process $url }

$server = New-Object PanelServer($listener, $PROJECT_ROOT, $PANEL_ROOT, $token)
try {
	$server.Run($IDLE_MINUTES * 60, $LOST_HOURS * 3600)
} finally {
	$listener.Close()
}

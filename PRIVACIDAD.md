# Privacidad de Fluira

*[English below](#privacy-in-fluira)*

Última revisión: 30 de diciembre de 2026. Vale para Fluira 5, la de esta página y la de Microsoft Store. Lo que cambia en Fluira 4 está [al final](#fluira-4).

**Lo tuyo se queda en tu equipo.** Fluira no tiene cuentas, anuncios ni estadísticas de uso, y tampoco servidores. No recoge datos personales, no los vende y no los comparte.

## Lo que guarda en tu equipo

En `%LOCALAPPDATA%\Fluira 5` o, si viene de Microsoft Store, en la carpeta que Windows le da, que se borra al desinstalarla:

- Tus ajustes, tus widgets, lo que escribes en sus notas, tareas y calendario, los programas fijos de la barra y los juegos del lanzador, con las portadas que les pongas y cuándo los abriste por última vez.
- De los vídeos del fondo, de los archivos que dejas en la isla y de la foto del escritorio, dónde están. De los cursores que elijas, una copia, y también cuáles tenías antes, para devolverlos.
- Las claves de tus IAs y, si lo enciendes, las conversaciones. Las cifra Windows con tu cuenta.
- Si conectas Discord, el permiso que le das y el secreto de tu aplicación, cifrados igual, y los canales que apuntes.
- Las últimas canciones que han sonado, con su carátula en pequeño, y cuántas veces las oyes. Se borran y se apagan en su página.
- Cuántas veces abres cada programa desde Inicio o el buscador, para ponerte antes los que más usas.
- Los tests de velocidad y los consejos que has quitado.
- `registro.txt`, un cuaderno con lo que le pasa a Fluira al abrirse, al cerrarse y cuando algo falla. No se manda a nadie.

La primera vez que se abre la 5, copia de Fluira 4 tus juegos, las notas del calendario y el idioma. Lo de la 4 se queda como estaba.

## Lo que mira para funcionar, sin guardarlo ni mandarlo

Cada cosa, solo si enciendes la función que la necesita:

- **Pantalla.** El cristal mira lo que tiene detrás para curvarlo, y lo mismo el Alt + Tab, los avisos y los menús. El fondo animado comprueba con copias muy pequeñas que se ve.
- **Ventanas y programas.** Su sitio, su título y su icono, para la barra, el Alt + Tab y las mascotas. Con el rendimiento, qué programas hay abiertos y lo que gasta cada uno.
- **Teclado y ratón.** Ve pasar las teclas para reconocer las suyas (la de Windows, Alt + Tab, las del volumen y los atajos que elijas), y no apunta ninguna. También si están puestos
  los bloqueos y qué idioma tiene el teclado. Del ratón, por dónde va.
- **Sonido.** Lo que suena, por graves, medios y agudos, para las olas y el fondo que se mueven con la música, y lo alto que suena cada programa, para las mezclas. No graba nada. Tu micrófono no lo
  escucha: solo lo silencia si se lo pides.
- **Música.** El título, el artista, la carátula y por dónde va la canción.
- **Tus archivos.** El buscador le pregunta por su nombre al índice que ya tiene Windows, e Inicio enseña los últimos que has abierto. No los abre ni mira lo que hay dentro.
- **Portapapeles.** Lo que copias, mientras Fluira está abierta. Se salta lo de los gestores de contraseñas.
- **Notificaciones de Windows.** Si las pones en la isla o en los avisos de cristal y le das permiso. No salen de tu equipo ni se guardan. Si solo cambias dónde salen o cuánto se ven,
  mueve su ventana desde fuera y no lee lo que dicen.
- **Carpetas de Windows.** Si cambias su aspecto, dónde están sus ventanas. No mira qué carpeta es ni lo que hay dentro.
- **Juegos.** Cuántos fotogramas dibuja el que está abierto: lo cuenta Windows. Fluira no entra en ningún juego ni lee su memoria.
- **Mando.** Lo que pulsas en él, para dibujarlo. Si lo envías a OBS, lo enseña en una página que solo se abre desde tu equipo.
- **Red.** Lo que baja y sube cada programa, los datos de tu conexión y las Wi-Fi de alrededor. Windows 11 cuenta eso último como ubicación y puede pedirte ese permiso. Fluira no usa tu ubicación.
- **Tu ordenador.** Con los consejos, sus piezas, sus discos, lo que se abre al encender y si hay antivirus y cortafuegos.
- **Discord.** Quién está en la llamada, quién habla y quién está silenciado.

## Con quién habla por internet

| Cuándo | Con quién | Qué manda |
|---|---|---|
| Al mirar si hay una versión nueva, y al descargarla si pulsas el botón. La de Microsoft Store no lo hace: la actualiza la tienda | GitHub | Nada tuyo |
| Si hablas con una IA | La que tú elijas (Anthropic, OpenAI, Google, Mistral, DeepSeek, xAI, Perplexity, OpenRouter o Groq). Con Ollama, LM Studio u otra que tengas en casa, nadie más | Lo que le escribes en esa conversación, y tu clave. Lo que hace con ello lo dicen sus normas |
| Si pones el tiempo | El [Instituto Meteorológico de Noruega](https://docs.api.met.no/doc/TermsOfService) | Las coordenadas de la ciudad que elijas, redondeadas. El nombre que buscas no sale de tu equipo |
| Si enciendes la letra | [LRCLIB](https://lrclib.net) | El título, el artista, el álbum y la duración de la canción |
| Al hacer un test de velocidad | Cloudflare o, si no contesta, un servidor de LibreSpeed | Datos al azar, para medir |
| Al mirar cómo va la conexión | Tu router y Cloudflare (`1.1.1.1`). También se pregunta por el nombre de una página, para ver si van los nombres | Nada tuyo |
| Si conectas Discord | Discord | El permiso que le das y lo que pulses. Si enciendes el perfil, el juego, la canción o el texto que quieras enseñar. De allí se bajan las fotos de quien está en la llamada |

Si buscas algo en internet desde Fluira, o pulsas un enlace, se abre tu navegador. Como en cualquier conexión, esos servicios ven tu dirección IP y tienen sus propias normas de privacidad.

## Cómo borrarlo todo

1. Si los usas, quita los cursores y el ecualizador, para que Windows y Equalizer APO vuelvan a como estaban. Y si diste permiso para contar los FPS, quítalo en **Medidores**: te saca del grupo de Windows que puede leer el rendimiento.
2. En **Ajustes**, apaga que se abra con Windows, y cierra Fluira.
3. Borra el programa y la carpeta `%LOCALAPPDATA%\Fluira 5`. Si usaste la 4, también `%LOCALAPPDATA%\Fluira`.

El permiso de Discord se quita en Discord, en **Ajustes de usuario → Aplicaciones autorizadas**.

## Fluira 4

Guarda lo suyo en `%LOCALAPPDATA%\Fluira` o, si se instala desde Microsoft Store, en la carpeta que Windows le da, que se borra al desinstalarla. No habla con ninguna IA, y tiene una cosa que
la 5 no tiene, Fluira MAX:

- Al activar un código, y una vez al mes después, manda al servidor de Fluira, en [Supabase](https://supabase.com) (París), el código o la licencia, si es Windows o Mac y una huella del equipo. La huella es un
  número que sale de tu instalación de Windows: sirve para contar en cuántos equipos está un código, y de ella no se puede sacar ni tu nombre ni qué equipo es.
- El servidor guarda la huella del código, la del equipo, si es Windows o Mac y cuándo lo vio por última vez. De tu dirección IP guarda durante una hora otra huella, para que nadie pueda
  ponerse a probar códigos. Al pulsar **Quitarlo de este equipo** se borra lo de ese equipo.
- De una compra guarda el número del pedido y si está pagado o devuelto. Quien cobra es [Polar](https://polar.sh/legal/privacy), y lo que escribas en su página se lo queda Polar: Fluira no lo ve.

## Dudas

Escríbelas en [Issues](https://github.com/apu123hospi/Fluira/issues). Si algo de esto cambia, se cuenta aquí y en las novedades de esa versión.

---

# Privacy in Fluira

Last reviewed: December 30, 2026. It covers Fluira 5, both the one from this page and the one from Microsoft Store. What's different in Fluira 4 is [at the end](#fluira-4-1).

**What's yours stays on your PC.** Fluira has no accounts, ads or usage statistics, and no servers either. It does not collect personal data, sell it or share it.

## What it keeps on your PC

In `%LOCALAPPDATA%\Fluira 5` or, if it comes from Microsoft Store, in the folder Windows gives it, which is deleted when you uninstall it:

- Your settings, your widgets, what you write in their notes, tasks and calendar, the apps pinned to the bar and the launcher's games, with the covers you give them and when you last opened them.
- For wallpaper videos, the files you leave in the island and the desktop photo, where they are. For the cursors you choose, a copy, and also which ones you had before, to bring them back.
- The keys of your AIs and, if you turn it on, the conversations. Windows encrypts them with your account.
- If you connect Discord, the permission you grant and your application's secret, encrypted the same way, and the channels you note down.
- The latest songs that have played, with a small copy of their cover, and how often you hear them. You can clear them and turn this off on its page.
- How many times you open each app from Start or search, to show the ones you use most first.
- Speed tests and the tips you have dismissed.
- `registro.txt`, a log of what happens to Fluira when it opens, when it closes and when something fails. It isn't sent to anyone.

The first time version 5 opens, it copies your games, calendar notes and language from Fluira 4. What belongs to version 4 stays as it was.

## What it looks at to work, without keeping or sending it

Each one, only if you turn on the feature that needs it:

- **Screen.** The glass looks at what is behind it so it can bend it, and so do Alt + Tab, notices and menus. The live wallpaper uses very small copies to check that it can be seen.
- **Windows and apps.** Their place, title and icon, for the bar, Alt + Tab and pets. With performance, which apps are open and what each one uses.
- **Keyboard and mouse.** It sees keys go by to recognize its own (the Windows key, Alt + Tab, the volume ones and the shortcuts you choose), and writes none of them down. Also whether the
  lock keys are on and which language the keyboard is in. For the mouse, where it is.
- **Sound.** What is playing, by low, middle and high tones, for the waves and the wallpaper that move to the music, and how loud each app is, for the mixes. It records nothing. It does not listen
  to your microphone: it only mutes it if you ask.
- **Music.** The title, artist, cover and position of the song.
- **Your files.** Search asks the index Windows already keeps, by name, and Start shows the last ones you opened. It does not open them or look at what is inside.
- **Clipboard.** What you copy, while Fluira is open. It skips what comes from password managers.
- **Windows notifications.** If you put them in the island or in the glass notices and give permission. They never leave your computer and are not kept. If you only change where they
  show up or how visible they are, it moves their window from outside and doesn't read what they say.
- **Windows folders.** If you change their look, where their windows are. It doesn't check which folder it is or what is inside.
- **Games.** How many frames the open one draws: Windows counts them. Fluira does not get inside any game or read its memory.
- **Controller.** What you press on it, to draw it. If you send it to OBS, it shows it on a page that only opens from your own PC.
- **Network.** What each app downloads and uploads, the details of your connection and the Wi-Fi networks around you. Windows 11 counts the last one as location and may ask you for that permission. Fluira does not use your location.
- **Your PC.** With tips, its parts, its disks, what opens at startup and whether there is an antivirus and a firewall.
- **Discord.** Who is in the call, who is talking and who is muted.

## Who it talks to over the internet

| When | Who | What it sends |
|---|---|---|
| When checking for a new version, and when downloading it if you press the button. The Microsoft Store one doesn't: the Store updates it | GitHub | Nothing of yours |
| If you talk to an AI | The one you choose (Anthropic, OpenAI, Google, Mistral, DeepSeek, xAI, Perplexity, OpenRouter or Groq). With Ollama, LM Studio or another one you have at home, nobody else | What you write in that conversation, and your key. Its own rules say what it does with that |
| If you add the weather | The [Norwegian Meteorological Institute](https://docs.api.met.no/doc/TermsOfService) | The coordinates of the city you choose, rounded. The name you search for never leaves your PC |
| If you turn on lyrics | [LRCLIB](https://lrclib.net) | The title, artist, album and length of the song |
| When running a speed test | Cloudflare or, if it doesn't answer, a LibreSpeed server | Random data, to measure |
| When checking how the connection is doing | Your router and Cloudflare (`1.1.1.1`). It also looks up the name of a page, to see whether names work | Nothing of yours |
| If you connect Discord | Discord | The permission you grant and what you press. If you turn on the profile, the game, song or text you want to show. The pictures of the people in the call are downloaded from there |

If you look something up on the internet from Fluira, or press a link, your browser opens. As with any connection, those services see your IP address and have their own privacy rules.

## How to delete everything

1. If you use them, remove the cursors and the equalizer, so Windows and Equalizer APO go back to how they were. And if you gave permission to count FPS, remove it in **Overlay**: it removes you from the Windows group that can read performance data.
2. In **Settings**, turn off opening with Windows, and quit Fluira.
3. Delete the program and the `%LOCALAPPDATA%\Fluira 5` folder. If you used version 4, also `%LOCALAPPDATA%\Fluira`.

The Discord permission is removed in Discord, under **User Settings → Authorized Apps**.

## Fluira 4

It keeps its things in `%LOCALAPPDATA%\Fluira` or, if installed from Microsoft Store, in the folder Windows gives it, which is deleted when you uninstall it. It doesn't talk to any AI, and it has
one thing version 5 doesn't, Fluira MAX:

- When you activate a code, and once a month after that, it sends Fluira's server, on [Supabase](https://supabase.com) (Paris), the code or the licence, whether it's Windows or Mac and a fingerprint of the PC. The
  fingerprint is a number worked out from your Windows installation: it is used to count how many PCs a code is on, and neither your name nor which PC it is can be worked out from it.
- The server keeps the fingerprint of the code, that of the PC, whether it's Windows or Mac, and when it last saw it. For one hour it keeps another fingerprint, of your IP address, so nobody can
  sit there trying codes. Pressing **Remove from this computer** deletes what belongs to that PC.
- For a purchase it keeps the order number and whether it's paid or refunded. [Polar](https://polar.sh/legal/privacy) takes the payment, and what you type on its page stays with Polar: Fluira never sees it.

## Questions

Post them in [Issues](https://github.com/apu123hospi/Fluira/issues). If any of this changes, it will be explained here and in that version's news.

-- What the "What's new" page shows, newest version first. The English lines match CHANGELOG.txt.
local _, ns = ...

ns.News = {
	{
		version = "1.2.1",
		enUS = {
			"The standard experience bar of WoW is now hidden from the start. You can show it again in the settings.",
		},
		deDE = {
			"Die Standard-EP-Leiste von WoW ist jetzt von Anfang an ausgeblendet. In den Einstellungen kannst du sie wieder einblenden.",
		},
	},
	{
		version = "1.2.0",
		enUS = {
			"New page \"Your pictures\": use your own pictures and GIFs as figures or as the filling of the bar. The included converter page prepares them. GIFs you made for GifStrike can be used right away.",
			"Your own 3D models (GLB files) can be used as well: the converter turns them into a rotating picture.",
			"3D figures: a link to a creature database, and you can paste the link of a creature or take your target.",
			"Texts: every piece of information can be switched on and off.",
			"This page with the news now has its own place in the menu.",
		},
		deDE = {
			"Neue Seite „Eigene Bilder“: Nutz eigene Bilder und GIFs als Figur oder als Füllung der Leiste. Die mitgelieferte Konverter-Seite bereitet sie vor. GIFs, die du für GifStrike gemacht hast, gehen sofort.",
			"Auch eigene 3D-Modelle (GLB-Dateien) gehen: Der Konverter macht daraus ein Bild, das sich dreht.",
			"3D-Figuren: Ein Link führt zu einer Kreaturen-Datenbank. Du kannst den Link einer Kreatur einfügen oder dein Ziel nehmen.",
			"Texte: Jede Angabe lässt sich einzeln ein- und ausschalten.",
			"Diese Seite mit den Neuigkeiten hat jetzt einen eigenen Platz im Menü.",
		},
	},
	{
		version = "1.1.0",
		enUS = {
			"New: guide lines while you move the bar. It snaps to the center, the screen edges and other parts of the interface.",
			"Hold Shift to move it freely. The guide lines can be turned off in the settings.",
		},
		deDE = {
			"Neu: Hilfslinien beim Verschieben. Die Leiste rastet an der Mitte, am Bildschirmrand und an anderen Teilen der Oberfläche ein.",
			"Mit gedrückter Umschalttaste verschiebst du sie frei. In den Einstellungen lassen sich die Hilfslinien abschalten.",
		},
	},
	{
		version = "1.0.0",
		enUS = {
			"First version.",
		},
		deDE = {
			"Erste Version.",
		},
	},
}

function ns.NewsLines(entry)
	return entry[GetLocale()] or entry.enUS
end

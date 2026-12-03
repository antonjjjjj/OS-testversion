// Standardlayout för Klassisk OS: en flytande dock längst ned i mitten med
//   grön startknapp | fästa program och öppna fönster (förstoras) | systemfält och klocka

var panel = new Panel;
panel.location = "bottom";
// Högt nog för att ikonerna ska få plats att växa när musen glider över
panel.height = Math.round(gridUnit * 3.1);
panel.alignment = "center";
try { panel.lengthMode = "fit"; } catch (e) {}   // bara så bred som innehållet
try { panel.floating = true; } catch (e) {}      // svävar med rundade hörn

// Grön startknapp med XP-startmeny
panel.addWidget("se.klassiskos.startmeny");

// Dockan med program
panel.addWidget("se.klassiskos.docka");

// Systemfält och klocka till höger
panel.addWidget("org.kde.plasma.systemtray");
var klocka = panel.addWidget("org.kde.plasma.digitalclock");
klocka.currentConfigGroup = ["Appearance"];
klocka.writeConfig("showDate", false);

// Bakgrund på alla skärmar
var skrivbord = desktops();
for (var i = 0; i < skrivbord.length; i++) {
    var d = skrivbord[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/KlassiskHimmel/");
}

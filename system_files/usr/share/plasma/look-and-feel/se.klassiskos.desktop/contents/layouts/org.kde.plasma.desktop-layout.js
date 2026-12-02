// Standardlayout för Klassisk OS: ett fast aktivitetsfält längst ned med
// startmeny (med sök) till vänster, fönsterlista i mitten och klocka till höger.

var panel = new Panel;
panel.location = "bottom";
panel.height = Math.round(gridUnit * 1.8);
panel.alignment = "left";
try { panel.floating = false; } catch (e) {}
try { panel.lengthMode = "fill"; } catch (e) {}

// Startmeny – Kickoff har inbyggd sökning (börja bara skriva)
var start = panel.addWidget("org.kde.plasma.kickoff");
start.currentConfigGroup = ["General"];
start.writeConfig("icon", "/usr/share/klassisk-os/start.svg");
start.writeConfig("menuLabel", "start");
start.writeConfig("favoritesPortedToKAstats", true);

// Snabbstart, som i XP
var snabb = panel.addWidget("org.kde.plasma.icontasks");
snabb.currentConfigGroup = ["General"];
snabb.writeConfig("launchers", ["applications:org.kde.dolphin.desktop", "applications:steam.desktop"]);
snabb.writeConfig("showOnlyCurrentDesktop", true);
snabb.writeConfig("groupingStrategy", 0);
snabb.writeConfig("maxStripes", 1);

// Fönsterlista med titlar (inte bara ikoner)
var uppgifter = panel.addWidget("org.kde.plasma.taskmanager");
uppgifter.currentConfigGroup = ["General"];
uppgifter.writeConfig("groupingStrategy", 0);
uppgifter.writeConfig("showOnlyCurrentDesktop", true);

panel.addWidget("org.kde.plasma.pager");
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

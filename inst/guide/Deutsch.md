# CryptoTaxonomy auf Deutsch

CryptoTaxonomy untersucht kryptografische Abhängigkeiten und hypothetische Risiken. Die Versionen für R und Python arbeiten unabhängig voneinander und verwenden denselben Datenbestand. Sie benötigen im Betrieb keinen Internetzugang.

## Einstieg

Nach der lokalen Installation aus dem jeweiligen Paketverzeichnis zeigt `run_reference_recipe("E10")` ein synthetisches Kryptoinventar. In Python wird die Funktion mit `from cryptotaxonomy.integration import run_reference_recipe` geladen, in R mit `library(cryptotaxonomy)`. Von vier Positionen ist eine eindeutig zugeordnet. Zwei sind ungeklärt, eine liegt außerhalb des unterstützten Algorithmusprofils.

Mit E11 lässt sich nachvollziehen, welche Anlagen gemeinsame Risikofaktoren besitzen und wie sich die gewichtete Betroffenheit bei einer angenommenen Umstellung ändert. Eine Betroffenheitsquote misst den Anteil der zugeordneten Positionen am Gesamtgewicht. Sie ist keine Eintrittswahrscheinlichkeit.

## Ergebnisse lesen

- SUPPORTED bedeutet, dass es im verwendeten Modell eine Herleitung gibt. Deren Voraussetzungen stehen im Begründungspfad.
- REFUTED bezeichnet eine ausdrücklich belegte Gegenposition.
- UNKNOWN bedeutet, dass keine der beiden Richtungen belegt ist. Die Frage bleibt offen.
- CONFLICT zeigt widersprüchliche Aussagen. Das Szenario wird zurückgewiesen.

Der [Anwenderleitfaden](Guide.md) beschreibt die Dateneingabe. [Katalog](Catalog.md), [Regeln](Reasoning.md) und [Risikomodelle](Risk.md) erklären die Methoden. Die [Quellen](Sources.md) dokumentieren ausgewählte Fundstellen. Die Bibliothek führt keine Verschlüsselung, Schlüsselgewinnung oder Netzwerksuche aus. Die externe fachliche Prüfung steht aus.

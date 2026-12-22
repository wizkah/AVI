.pragma library

// Nur Text. Neue Fragen hier anhängen; die Seite zeigt sie in dieser Reihenfolge.
const entries = [
    { q: "Wer steckt hinter dem Acroamatic Vril Impostator?",
      a: "SIE. Offiziell natürlich niemand, aber genau das würden SIE auch behaupten." },
    { q: "Was bedeutet „Acroamatic Vril Impostator“?",
      a: "Acroamatisch heißt: nur für Eingeweihte. Vril ist die Kraft, die es nicht gibt. Impostator ist ein Hochstapler. Zusammen also ein Geheimnis, das nur Eingeweihte nicht haben." },
    { q: "Wer sind SIE?",
      a: "Das wissen WIR nicht. SIE wissen es, verraten es aber nicht. Vorsicht: Am Satzanfang ist SIE von „sie“ und „Sie“ kaum zu unterscheiden. Das ist kein Zufall, sondern Rechtschreibung, und wer hat wohl die Rechtschreibung erfunden?" },
    { q: "Was ist der Hildegard’sche Orgon-Akkumulator?",
      a: "Ein Brett aus Dinkelspelz und Eisenwolle mit einem Bergkristall obendrauf. Es sammelt Orgon, bis jemand fragt, wie viel. Dann war es gerade eben noch voll." },
    { q: "Wohin zeigt der Kompass?",
      a: "Auf wahren Norden. Der wahre Norden zeigt immer dorthin, wo Bielefeld liegen sollte. Steht man genau dort, wo Bielefeld nicht ist, dreht sich die Nadel beleidigt im Kreis." },
    { q: "Gibt es Bielefeld?",
      a: "SIE haben Bielefeld erfunden und bezahlen Leute dafür, mit Bielefelder Kennzeichen herumzufahren. Wer schon einmal dort war, hat lediglich eine sehr überzeugende Umleitung gesehen." },
    { q: "Was macht der Vril-Analysenator?",
      a: "Er analysiert Vril. Da keines da ist, hat er sehr viel Zeit für Nachkommastellen. SIE bezeichnen das als Grundlagenforschung und haben Fördergeld beantragt." },
    { q: "Warum wackelt die Anzeige der Mondphase?",
      a: "Der Mond ist echt, berechnet aus der Systemzeit. Das Zittern stammt vom Hausmeister des Mondes, den SIE nach der dritten Nachkommastelle eingespart haben." },
    { q: "Was misst „Skeptiker im Raum“?",
      a: "Stirnrunzeln pro Minute. Werte über null bedeuten, dass SIE jemanden geschickt haben. Werte von null bedeuten, dass er sich gut tarnt." },
    { q: "Hat Hildegard von Bingen den Akkumulator wirklich erfunden?",
      a: "SIE sagen Nein, weil Hildegard seit 1179 tot ist und es damals keinen Baumarkt gab. Ein so wasserdichtes Alibi lässt sich nur von langer Hand vorbereiten." },
    { q: "Ist der WLAN-Smog gefährlich?",
      a: "Nur für Router. SIE leiten darüber die Passwörter aller Menschen in eine große Schublade, in der sie nie wieder jemand findet. Deshalb weiß auch niemand seines." },
    { q: "Ist die Erde flach?",
      a: "Jedenfalls dort, wo Bielefeld fehlt. SIE behaupten, sie sei eine Kugel, weil Kugeln schwerer zu fegen sind und damit keiner unter den Rand schaut." },
    { q: "Warum drehen sich die Sterne nach einem Doppelklick zurück?",
      a: "Ordnungsamt. SIE dulden schief geparkte Sterne höchstens bis zum zweiten Klick. Die zwei Sekunden Bedenkzeit hat die Gewerkschaft der Zacken erstritten." },
    { q: "Warum hat der Vril-Analysenator keine Regler?",
      a: "Er hatte welche. Dann haben alle die Resonanz auf hundert gedreht und wollten ihren Nobelpreis. Seitdem wird nur noch abgelesen, und SIE drehen heimlich selbst." },
    { q: "Gibt es eine Alternative zu den Sternen?",
      a: "Ja: den Mittwoch. Er hat keine Zacken, kommt zuverlässig wieder und wurde noch nie bei einem Horoskop erwischt. SIE arbeiten bereits an seiner Abschaffung." },
    { q: "Was sind die Streifen auf dem Bildschirm?",
      a: "Kondensstreifen. SIE fliegen nachts durch das Gerät. Mit „Klare Sicht“ sieht man sie nicht mehr, SIE einen aber umso besser." },
    { q: "Wo sind meine Socken?",
      a: "In der Waschmaschine gibt es einen Seitenausgang nach Bielefeld. Mehr dürfen wir nicht sagen, wir haben selbst nur noch linke." },
    { q: "Darf der Orgon-Akkumulator in die Spülmaschine?",
      a: "Nur im Schonprogramm und bei abnehmendem Mond. Sonst quillt der Dinkel, die Eisenwolle rostet, und übrig bleibt ein Frühstück, das niemand erklären kann." },
    { q: "Warum ist die Banane krumm?",
      a: "Damit sie auf keinen Kompass passt. Eine gerade Banane würde nach Norden zeigen und alles verraten." },
    { q: "Können Tauben WLAN empfangen?",
      a: "Nur die grauen, also alle. Das Nicken beim Gehen ist die Suche nach dem besten Balken. Weiße Tauben sind noch in der Einrichtung und warten auf das Passwort aus der großen Schublade." },
    { q: "Was bedeutet „Das Brett ist (noch) ein Brett“?",
      a: "Das ist die ehrlichste Meldung des Vril-Analysenators. SIE haben mehrfach versucht, das Wort „noch“ zu streichen, denn es macht den Brettern Hoffnung." },
    { q: "Hilft ein Aluhut?",
      a: "Gegen Regen mäßig. Gegen SIE nur, wenn er mit der glänzenden Seite nach Bielefeld getragen wird, und niemand weiß, wo das ist. Genial, das muss man IHNEN lassen." },
    { q: "Ist der Acroamatic Vril Impostator ein Hochstapler?",
      a: "Er stapelt Dinkel, Eisenwolle und Spaghetti. Höher hat es noch keiner gebracht, ohne dass SIE das Ordnungsamt gerufen haben." },
    { q: "Ist diese FAQ von IHNEN zensiert?",
      a: "Nein. In ▮▮▮▮▮▮ Weise. SIE haben lediglich ▮▮▮ kleine Stellen ▮▮▮▮▮▮▮▮▮ verbessert." },
    { q: "Was passiert, wenn ich zu viele Fragen stelle?",
      a: "Nichts. Solange es die falschen sind, brauchen SIE keine Angst vor den Antworten zu haben. Diese hier war übrigens eine davon." },
    { q: "Wohin gehen mein Kompass und mein Standort?",
      a: "Nirgendwohin. Beides bleibt auf dem Gerät, da können SIE lange warten. Wer die App aus dem Netz lädt, verrät dem Server allerdings wie überall seine IP-Adresse." },
    { q: "Darf man den Acroamatic Vril Impostator nachbauen?",
      a: "Ja, auch wenn SIE toben: freie Software unter der GNU GPL, Version 3 oder neuer, ohne jede Gewähr. Sie baut auf Qt und krelantis::ui auf.",
      links: [
          { text: "Quellcode", url: "https://github.com/wizkah/AVI" },
          { text: "Lizenz", url: "https://github.com/wizkah/AVI/blob/main/LICENSE" },
          { text: "Fremdkomponenten", url: "https://github.com/wizkah/AVI/blob/main/THIRD-PARTY-NOTICES.md" }
      ] }
]

// Nur auf GitHub Pages (Menüpunkt "Hinweis").
const notice = [
    { q: "Dies ist eine Demo",
      a: "Diese Seite zeigt, was der Code im Repository kann. Sie ist Satire: Orgon, Vril und alle Messwerte sind frei erfunden. Ohne jede Gewähr.",
      links: [
          { text: "Quellcode auf GitHub", url: "https://github.com/wizkah/AVI" },
          { text: "Lizenz", url: "https://github.com/wizkah/AVI/blob/main/LICENSE" }
      ] }
]

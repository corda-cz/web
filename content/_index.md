---
title: VLK Corda
# Úvodní stránka = seznam bloků. Pořadí, skrytí a texty upravují editoři v CMS.
# Každá informace má na stránce jedno místo:
#   čísla (věk, cena, kapacita)  → blok "fakta" (data z Ročníku)
#   termíny                       → blok "rocnik"
#   přihlašování a podmínky       → blok "prihlaska"
#   kontakty a sítě               → blok "spojeni"
# Pozadí se střídá automaticky; "pozadi: tmave" blok zvýrazní.
bloky:
  - typ: uvod
    nadpis: Staň se srdcařem i ty!
    text: Pro rovery, kteří hledají zážitky, inspiraci, trochu duchovna i hranice svých možností.
    druhe_tlacitko:
      text: Co tě čeká
      odkaz: "#o-kurzu"
    fotky:
      - src: media/foto/beh.jpg
        alt: Start závodu v běhu na letním táboře Cordy
      - src: media/foto/lanove.jpg
        alt: Účastník leze po žebříku k lanové překážce v lese
      - src: media/foto/diskuse.jpg
        alt: Diskuse v kruhu pod stromem
      - src: media/foto/prace.jpg
        alt: Účastníci společně přerovnávají dřevo

  - typ: fakta

  - typ: zamereni
    kotva: o-kurzu
    menu: O kurzu
    nadpis: Co je Corda
    text: >-
      Lesní kurz s dlouhou tradicí, který od ročníku 2027 pořádáme jako vůdcovský
      podle nového modelu skautského vzdělávání. Připravíme tě na průvodcovskou
      i vůdcovskou zkoušku – a hlavně ti dáme zážitky, kamarády a odvahu vést druhé.
    dlazdice:
      - nazev: Zážitek
        text: Táboření v lesích, hry, výpravy i lanové překážky. Zjistíš, kde jsou tvoje hranice.
        foto: media/foto/zazitek.png
        alt: Účastník na lanové překážce
      - nazev: Duchovno
        text: Prostor zastavit se a přemýšlet – o sobě, o službě i o tom, proč skautujeme.
        foto: media/foto/duchovno.jpg
        alt: Svíčky na trávě při večerním programu
      - nazev: Praktičnost
        text: Metodika, bezpečnost, hospodaření i vedení oddílu. Všechno si hned vyzkoušíš v praxi.
        foto: media/foto/prakticnost.jpg
        alt: Ruce vážou uzel na dřevěné tyči
      - nazev: Společenství
        text: Parta roverů z celé republiky a tým, který tě podrží.
        foto: media/foto/diskuse.jpg
        alt: Skupina při diskusi v lese

  - typ: rocnik
    kotva: terminy
    menu: Termíny
    nadpis: Termíny 2027

  - typ: prihlaska
    kotva: prihlaska
    menu: Přihláška
    pozadi: tmave

  - typ: tym
    kotva: tym
    menu: Tým
    nadpis: Kdo stojí za Cordou
    nadpis_hoste: Koho také můžeš potkat

  - typ: text_foto
    nadpis: Sursum corda – vzhůru srdce
    text: |
      Corda vznikla v roce 1998 jako lesní kurz pro mladší rovery, sesterský ke&nbsp;kurzu Sursum.
      Jméno pochází z latinského hesla *sursum corda – vzhůru srdce*: mladé rovery chceme
      chytit za srdce, aby se vydali na cestu služby.
    foto: media/foto/bohosluzba.jpg
    alt: Účastníci v krojích při bohoslužbě pod širým nebem
    strana: vlevo

  # Skryto, dokud tým nedodá otázky a odpovědi, které nejsou jinde na stránce
  # (např. proč nekoedukovaný kurz, duchovní program, práce mezi částmi, co s sebou).
  - typ: faq
    skryt: true
    kotva: otazky
    nadpis: Časté otázky
    otazky: []

  - typ: spojeni
    kotva: kontakt
    menu: Kontakt
    nadpis: Zůstaň v kontaktu
    text: Novinky, fotky a připomínky termínů dáváme na Instagram. S čímkoli dalším nám napiš.
    fotky:
      - src: media/foto/lanove.jpg
        alt: Lanová překážka
      - src: media/foto/prace.jpg
        alt: Společná práce
      - src: media/foto/beh.jpg
        alt: Závod v běhu
---

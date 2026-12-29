---
title: Quality.Setup.EnsureDefaults
audience: developer, admin
keywords: gæði, uppsetning, sjálfgefið, númeraröð, niðurstöður, upprunastilling
locale: is-is
---

```json
{"type":"Quality.Setup.EnsureDefaults","data":{"expectedCount":28}}
```

Stofnar sjálfgefna uppsetningu gæðastjórnunar sem vantar í núverandi fyrirtæki. Kallar á opinbera aðferð Microsoft `Qlty. Auto Configure.EnsureBasicSetupExists(false)`, sömu aðgerð og Microsoft keyrir þegar appið er sett upp. Notaðu hana í fyrirtæki sem var stofnað eftir að gæðastjórnun var sett upp.

Hún stofnar aðeins það sem vantar. Færslum og gildum sem eru til er aldrei breytt, þau endurstillt eða þeim eytt.

| Valfrjáls lykill | Gildi |
| --- | --- |
| `expectedCount` | Fjöldi efstu atriða sem vantar og kallið stofnar |

**Talningareining.** Eitt fyrir hvert atriði sem vantar: uppsetningarfærslan (1), númeraröðin `QLTYDEFAULT` aðeins þegar `Quality Inspection Nos.` er autt og röðin er ekki til (1), sjálfgefnu niðurstöðurnar `INPROGRESS`, `FAIL` og `PASS` aðeins þegar engin niðurstaða er til (3), og hver afhent upprunastilling sem vantar (1 hver; Business Central 29.0 afhendir 23). Tómt fyrirtæki telur því 28. Talan kemur úr þinni eigin forskoðun: kallaðu án `expectedCount` í sama fyrirtæki og sendu töluna sem beðið er um, því annað fyrirtæki eða síðari útgáfa af Business Central getur gefið aðra tölu. Vörpunarlínur sem bætt er við aftur (`mappingLinesAdded`) og úthlutun `QLTYDEFAULT` raðar sem er til á autt uppsetningarsvæði (`numberSeriesAssigned`) eru sýndar en ekki taldar.

**Forskoðun.** Þegar Krefjast staðfestingar fyrir óafturkræf skilaboð er virkt er kalli án `expectedCount` hafnað með `ConfirmationRequired`; skilaboðin telja upp það sem vantar og engu er breytt. Sendu fjöldann til að keyra. Öðrum fjölda er hafnað með `ConfirmationMismatch` áður en nokkru er breytt. Þegar stillingin er óvirk keyrir kall án `expectedCount`. Þegar ekkert vantar keyrir kall án `expectedCount` og skilar tómum `created` lista. Þegar aðeins ótaldar breytingar eru eftir (núverandi `QLTYDEFAULT` númeraröð sem á að úthluta, eða einhver vantandi vörpunarlína sem á að bæta við) er kalli samt hafnað með `ConfirmationRequired` og engu er breytt; sendu `expectedCount: 0` til að keyra.

**Svar.** `created` telur upp það sem kallið stofnaði, `existing` það sem var þegar til, og `skipped` sýnir `result` með ástæðunni `results exist` þegar einhver niðurstaða er til (þá er engin sjálfgefin niðurstaða stofnuð). Afhent upprunastilling sem hefur verið eytt telst vanta og er stofnuð aftur.

**Færsla.** Microsoft staðfestir (Commit) inni í aðgerðinni; því Commit er sleppt svo villa bakfærir allt sem kallið stofnaði. Eftir kallið ber tegundin saman það sem var stofnað og forskoðunina og bakfærir með `BusinessCentralError` ef það stemmir ekki. Óþekktum lyklum er hafnað með `UnknownParameter`.

**Heimildir.** Úthlutaðu `BIFROST QM Full ori` (inniheldur `QltyMgmt - Admin` frá Microsoft) ásamt vinnsluhlutverki Foundation. Notandinn þarf líka skrifaðgang að `No. Series` og `No. Series Line`, sem `QltyMgmt - Admin` veitir ekki; grunnhlutverk eins og `D365 BUS FULL ACCESS` veitir hann. Lestrar- og grunnsöfnin geta ekki keyrt þessa tegund.

**Ekki í boði.** Endurstilling afhentrar upprunastillingar: aðferðir Microsoft til að endurstilla, eyða og greina afhentar stillingar eru innri (internal) í Business Central 29.0.

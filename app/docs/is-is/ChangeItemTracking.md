# Quality.Disposition.ChangeItemTracking

Breytir lotu-, rað- eða pakkanúmeri, eða fyrningardagsetningu, fallins eða staðins magns einnar skoðunar með staðlaðri gæðaráðstöfun Microsoft (`Change Item Tracking`, kóðaeining `Qlty. Disp. Change Tracking`). Stofnar endurflokkunarlínu vöru, eða endurflokkunarlínu vöruhúss í birgðageymslu með stýrðri frágangi og tínslu, í bunkanum sem er tilgreindur í uppsetningu gæðastjórnunar. `postImmediately=true` bókar hana í sama kalli.

Auðkenndu nákvæma skoðun, ásamt endurskoðun hennar, með `inspectionSystemId`. Skoðunin verður að tilgreina lotu-, rað- eða pakkanúmer; þessi tegund bætir ekki rakningu við birgðir án rakningar. Sendu að minnsta kosti eitt af `newLotNo`, `newSerialNo`, `newPackageNo` (hvert allt að 50 stafir) eða `newExpirationDate` (`YYYY-MM-DD`), ásamt `quantityBasis` (`failed` eða `passed`) og `confirm=true`. Valfrjálst `quantity` (jákvætt magn í grunneiningu) kemur í stað magns viðmiðsins; sjá Mörk magns. Valfrjálsir nákvæmir kóðar `sourceLocationCode` (10 stafir) og `sourceBinCode` (20) takmarka staðlað val uppruna; síusegðum er hafnað. Sjálfgefið gildi `postImmediately` er false (aðeins undirbúið).

```json
{"type":"Quality.Disposition.ChangeItemTracking","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","newLotNo":"LOT-QA-01","confirm":true,"expectedCount":1}}
```

Svarið tilgreinir `posted` og telur upp það sem kallið stofnaði: `journalLines` (með núverandi og nýju lotu-, rað- og pakkanúmeri og nýrri fyrningardagsetningu), `warehouseJournalLines`, og eftir bókun `ledgerEntries` (millifærslufærslur út og inn) og `warehouseEntries`.

**Mörk magns.** Magni yfir mörkum er hafnað með `PreconditionFailed` og `parameter` = `quantity`; `expected` tilgreinir hæsta leyfða magn. Ekkert er skrifað.

- Magnið, sent eða fengið úr `quantityBasis`, má ekki vera meira en birgðirnar.
- Skoðað magn er ekki mörk: Microsoft breytir fyrningardagsetningu lotu aðeins fyrir allt eftirstandandi magn hennar, sem getur verið meira en var skoðað.
- Birgðir eru grunnmagn vörunnar, afbrigðisins og lotu-, rað- eða pakkanúmersins á staðsetningunni og í hólfinu. Frátekningar, tínslur og línur sem bíða í færslubók eru ekki dregnar frá. Þegar birgðirnar eru í fleiri en einu hólfi eru mörkin summa þeirra án móttökuhólfa og leiðréttingarhólfsins.
- Reglan er sú sama hvort sem `postImmediately` er true eða false. Ekki er lengur hægt að undirbúa línu áður en vörurnar eru komnar í birgðir. Þessi tegund athugar ekki aftur þegar undirbúin lína er bókuð síðar og nokkrar undirbúnar línur geta samanlagt farið yfir birgðirnar.
- Þegar hvorki beiðnin né skoðunin hefur staðsetningu og birgðirnar eru í fleiri en einu hólfi getur Business Central hafnað með eigin skilaboðum. Þá er heldur ekkert skrifað.

Höfnun áður en nokkru er breytt skilar villum af tiltekinni gerð með `parameter`, `expected` og `nextStep`: ekkert nýtt gildi, gildi lengra en 50 stafir, ranglega sniðin dagsetning, `inspectionSystemId` sem vantar eða er ranglega sniðið, `confirm` ekki true, óþekktir lyklar, síusegðir, óþekkt skoðun, skoðun án rakningar, magn núll og magn umfram birgðir. Höfnun Microsoft (endurflokkunarbunka vantar, eða ný fyrningardagsetning fyrir aðeins hluta lotu: Microsoft breytir dagsetningu lotu aðeins fyrir allt eftirstandandi magn hennar) og síðbúin villa skilja hvorki eftir línur né færslur.

Kallandi þarf `BIFROST QM Full ori` og staðlaðar heimildir Microsoft fyrir vörubók, vörurakningu og bókun; engar heimildir Microsoft eru auknar. Les- og grunnhlutverkum er hafnað.

Þetta er **ekki ídempótent**. Endurtekin beiðni sem aðeins undirbýr línur bætir línum við aftur. Bókaðar færslur breyta auðkenni birgða og kallið afturkallar þær ekki. Engin eyðingartegund og engin afturköllunartegund er til.

**Bókað kall er ekki bókað tvisvar.** Með `postImmediately: true` skráir appið bókunina. Sama kalli fyrir sömu skoðun (sami magngrunnur, sama magn, sami uppruni, sama nýja lotu-, rað- og pakkanúmer og sama nýja fyrningardagsetning) er hafnað með `PreconditionFailed` á `inspectionSystemId`; skeytið segir hvenær það var bókað og ekkert breytist, svo kallandi sem missti svarið getur sent kallið aftur. `confirm` og `expectedCount` teljast ekki með. Kall með öðrum uppruna, öðru magni eða nýju númeri er bókað. Til að gera sömu breytingu aftur skal bóka hana í endurflokkunarbók birgða í Business Central. Bókanir sem voru gerðar fyrir þessa útgáfu eru ekki skráðar.

Venjuleg gæðabókun Microsoft staðfestir á undan einstökum línum. Umbúðirnar binda staðlaða bókun með bælingu staðfestinga og banna beinar staðfestingar, svo höfnun bakfærir stofnun lína og bókun saman. Með `Omit Commit` ber kallandi viðbót ábyrgð á færslunni. Engu prufu-, leyfis-, samþykkis- eða ytri þjónustuástandi er breytt.

Foundation beitir forskoðun óafturkræfra aðgerða: `expectedCount` telur eina skoðun (sendu `1`). Öðru gildi er hafnað áður en nokkru er breytt. Þegar Krefjast staðfestingar fyrir óafturkræf skilaboð er virkt í Uppsetningu Bifröst (virkt sjálfgefið) les það að sleppa `expectedCount` fjöldann og breytir engu. Þetta kemur ekki í stað `confirm=true`.

Beiðnin er athuguð áður en spurt er. Röng beiðni fær sömu höfnun með og án `expectedCount`, líka þegar fjöldinn er rangur. `ConfirmationRequired` merkir því að beiðnin stóðst athuganirnar og textinn nefnir númer skoðunarinnar (og númer endurskoðunar ef við á). Það tryggir ekki að kallið heppnist: Business Central athugar sjálft uppsetningu, heimildir og birgðir þegar kallið keyrir og getur enn hafnað því.

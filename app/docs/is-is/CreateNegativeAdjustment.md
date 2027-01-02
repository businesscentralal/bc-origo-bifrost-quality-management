# Quality.Disposition.CreateNegativeAdjustment

Afskrifar fallið eða staðist magn tiltekinnar skoðunar með neikvæðri birgðaleiðréttingu í gegnum staðlað ráðstöfunarviðmót gæðastjórnunar Microsoft (`Dispose with Negative Inventory Adjustment`). Leiðréttingarlínurnar eru stofnaðar í vörufærslubókarbunkanum sem uppsetning gæðastjórnunar tilgreinir. Þær eru þar áfram nema `postImmediately=true`, sem bókar þær og lækkar birgðir.

Auðkenndu nákvæma skoðun, ásamt endurskoðun hennar, með `inspectionSystemId`. Sendu `quantityBasis` (`failed` eða `passed`) og `confirm=true`. Valkvætt: `quantity` (grunnmagn hærra en núll sem er afskrifað í stað alls magns viðmiðsins; sjá Mörk magns), nákvæm `sourceLocationCode` (10 stafir) og `sourceBinCode` (20) án síunarsetningafræði, `reasonCode` (10 stafir) og `postImmediately` (sjálfgefið `false`, aðeins undirbúið).

```json
{"type":"Quality.Disposition.CreateNegativeAdjustment","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","reasonCode":"SCRAP","postImmediately":false,"confirm":true,"expectedCount":1}}
```

Svarið segir hvort línurnar voru bókaðar (`posted`), telur upp færslubókarlínur sem eru eftir í færslubók (`journalLines`) og vörufærslurnar sem voru skrifaðar (`ledgerEntries`).

**Mörk magns.** Magni yfir mörkum er hafnað með `PreconditionFailed` og `parameter` = `quantity`; `expected` tilgreinir hæsta leyfða magn. Ekkert er skrifað.

- Magnið, sent eða fengið úr `quantityBasis`, má ekki vera meira en birgðirnar.
- `quantityBasis` takmarkar ekki `quantity` sem er sent: hægt er að afskrifa lotu sem var skoðuð með úrtaki umfram fallið magn hennar. `quantity` sem er sent má ekki vera meira en skoðað magn (`Source Quantity (Base)` á skoðuninni). Ef það er núll gilda aðeins birgðamörkin. Þegar farið er yfir bæði mörkin tilgreinir `expected` þau lægri.
- Birgðir eru grunnmagn vörunnar, afbrigðisins og lotu-, rað- eða pakkanúmersins á staðsetningunni og í hólfinu. Frátekningar, tínslur og línur sem bíða í færslubók eru ekki dregnar frá. Þegar birgðirnar eru í fleiri en einu hólfi eru mörkin summa þeirra án móttökuhólfa og leiðréttingarhólfsins.
- Reglan er sú sama hvort sem `postImmediately` er true eða false. Ekki er lengur hægt að undirbúa línu áður en vörurnar eru komnar í birgðir. Þessi tegund athugar ekki aftur þegar undirbúin lína er bókuð síðar og nokkrar undirbúnar línur geta samanlagt farið yfir birgðirnar.
- Þegar hvorki beiðnin né skoðunin hefur staðsetningu og birgðirnar eru í fleiri en einu hólfi getur Business Central hafnað með eigin skilaboðum. Þá er heldur ekkert skrifað.

Kallandi þarf `BIFROST QM Full ori` og staðlaðar heimildir Microsoft fyrir vörufærslubók og bókun. Lestrarhlutverkinu og grunnhlutverkum er hafnað.

Aðgerðin er **ekki ídempótent**. Endurtekin beiðni sem aðeins undirbýr línur bætir línum við aftur. Bókaðar færslur breyta birgðum og kallið afturkallar þær ekki. Engin eyðingargerð og engin „bakfæra leiðréttingu“ gerð er til.

**Bókað kall er ekki bókað tvisvar.** Með `postImmediately: true` skráir appið bókunina. Sama kalli fyrir sömu skoðun (sami magngrunnur, sama magn, sama upprunastaðsetning og sama hólf og sami ástæðukóði) er hafnað með `PreconditionFailed` á `inspectionSystemId`; skeytið segir hvenær það var bókað og ekkert breytist, svo kallandi sem missti svarið getur sent kallið aftur.

- Magnið sjálft ræður, ekki hvernig það var gefið upp: `quantity` 3 er það sama og ekkert `quantity` þegar fallið magn er 3.
- Uppruninn gildir eins og hann var sendur: kall sem tilgreinir staðsetninguna er ekki sama kall og það sem sleppir henni. `confirm` og `expectedCount` teljast ekki með.
- Kall með öðrum magngrunni, öðru magni, öðrum uppruna eða öðrum ástæðukóða er bókað ef það stenst aðrar athuganir.
- Síðari leiðrétting í Business Central opnar kallið ekki aftur. Til að afskrifa sama magn einu sinni enn skal bóka neikvæða leiðréttingu í birgðabók í Business Central.
- Bókanir sem voru gerðar fyrir þessa útgáfu eru ekki skráðar.

Staðlað bókun Microsoft keyrir með bældar staðfestingar og bannaðar beinar staðfestingar. Höfnun, til dæmis vantar færslubókarbunka, sniðmát krefst bókunarskýrslu eða seint bilun, bakfærir línur og bókun saman. Staðsetningar með stýrða vörslu og tínslu nota vöruhúsafærslubók; þar er aðeins stutt að undirbúa. Með `Omit Commit` ber kallandi viðbót ábyrgð á færslunni.

Foundation notar einnig staðlaða forskoðun óafturkræfra aðgerða: sendu `expectedCount=1` fyrir eina skoðun. Fjölda sem er ekki 1 er hafnað áður en nokkru er breytt. Þetta kemur ekki í stað `confirm=true`.

Beiðnin er athuguð áður en spurt er. Röng beiðni fær sömu höfnun með og án `expectedCount`, líka þegar fjöldinn er rangur. `ConfirmationRequired` merkir því að beiðnin stóðst athuganirnar og textinn nefnir númer skoðunarinnar (og númer endurskoðunar ef við á). Það tryggir ekki að kallið heppnist: Business Central athugar sjálft uppsetningu, heimildir og birgðir þegar kallið keyrir og getur enn hafnað því.

Sérhver höfnun áður en staðlaða ráðstöfunin stofnar línu er týpuð með `parameter`, `expected` og `nextStep`: `inspectionSystemId` vantar eða er gallað, `confirm` er ekki true, óþekktir lyklar, síunarsetningafræði, óþekkt skoðun, núllmagn, magn yfir mörkum, bókað kall sem var þegar bókað og ástæðukóði lengri en 10 stafir.

Færslubókarlínur nota staðlað jákvætt magn með færslugerðinni Neikvæð leiðrétting. Bókaðar birgðafærslur bera neikvætt birgðamagn.

Sé `quantity` ekki sent og fallið eða staðist magn sem `quantityBasis` tilgreinir er núll eða minna er svarið `PreconditionFailed` með `parameter` = `quantityBasis`. Texti Business Central er áfram í `error`. Höfnun sem passar við ekkert þekkt skilyrði heldur `BusinessCentralError` og hefur `nextStep`.

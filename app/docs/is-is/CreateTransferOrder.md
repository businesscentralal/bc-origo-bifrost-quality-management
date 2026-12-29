# Quality.Disposition.CreateTransferOrder

Stofnar millilagerfærslu(r) fyrir fallnar eða staðnar birgðir einnar skoðunar með stöðluðu ráðstöfunarviðmóti gæðastjórnunar Microsoft (`Create Transfer Order`), til dæmis til að senda fallnar birgðir á sóttkvíarstaðsetningu. Millilagerfærslan er stofnuð og skilin eftir opin: ekkert er sent, móttekið eða bókað. Svarið telur upp `transferOrderNos`.

Auðkenndu skoðunina, ásamt endurskoðun hennar, með `inspectionSystemId`. Sendu `quantityBasis` (`failed` eða `passed`), nauðsynlegt `destinationLocationCode` og `confirm=true`. Valfrjálst: `quantity` (tiltekið grunnmagn stærra en núll), nákvæmt `sourceLocationCode` (10 stafir) og `sourceBinCode` (20), `destinationBinCode` (20, sjá neðar) og `inTransitLocationCode` (10). Síusetningafræði í staðsetningar- eða hólfskóðum er hafnað. Án staðsetningar á leiðinni notar Microsoft flutningsleiðina milli staðsetninganna, annars er flutningurinn beinn.

```json
{"type":"Quality.Disposition.CreateTransferOrder","data":{"inspectionSystemId":"<inspection-SystemId>","quantityBasis":"failed","destinationLocationCode":"QUARANTINE","confirm":true,"expectedCount":1}}
```

**Áfangahólf.** `destinationBinCode` er sett sem `Transfer-To Bin Code` á hverja línu millilagerfærslunnar sem kallið stofnar. Það er áætlaða hólfið á pöntuninni: með vöruhúsamóttöku gengur hólfið í haus móttökunnar fyrir. Sé því sleppt, eða sé það autt, setur Business Central sjálfgefið hólf vörunnar á áfangastaðnum, eða skilur það eftir autt. Áfangastaðurinn verður að krefjast hólfa og má ekki nota stýrðan frágang og stýrða tínslu (`PreconditionFailed`, athugað fyrst), og hólfið verður að vera til á þeim stað (`RecordNotFound`). Báðar hafnanir hafa `parameter` = `destinationBinCode` og ekkert er stofnað.

**Mörk magns.** `quantityBasis` takmarkar ekki `quantity` sem er sent, en það má ekki vera meira en skoðað magn (`Source Quantity (Base)` á skoðuninni, þegar það er ekki núll). Meira magni er hafnað með `PreconditionFailed` og `parameter` = `quantity`; `expected` tilgreinir hæsta leyfða magn. Þegar birgðirnar eru í fleiri en einu hólfi hafnar Business Central einnig magni umfram það sem hólfin geyma þegar færslan er stofnuð. Að öðru leyti ber þessi tegund magnið ekki saman við birgðir.

Kallandi þarf `BIFROST QM Full ori` og staðlaðar heimildir Microsoft fyrir millilagerfærslur; lestrarhlutverk og grunnhlutverk er hafnað. Höfnun frá Microsoft (uppsetning, staðsetningar, hólf) eða seinbúin villa bakfærir allt sem kallið gerði. Með `Omit Commit` ber kallandi viðbót ábyrgð á færslunni.

Þetta er **ekki ídempótent**. Endurtekin heppnuð beiðni getur stofnað aðra millilagerfærslu. Ekki endurtaka heppnaða beiðni sjálfvirkt. Engin skilaboðategund til að eyða eða hætta við er til; fjarlægðu óæskilega millilagerfærslu í Business Central.

Foundation beitir staðlaðri forskoðun óafturkræfra aðgerða: sendu `expectedCount=1` fyrir skoðunina (ekki fjölda millilagerfærslna). Fjölda sem er ekki 1 er hafnað áður en nokkru er breytt; ef honum er sleppt er fjöldinn lesinn og engu breytt meðan Krefjast staðfestingar fyrir óafturkræf skilaboð er virkt.

Beiðnin er athuguð áður en spurt er. Röng beiðni fær sömu höfnun með og án `expectedCount`, líka þegar fjöldinn er rangur. `ConfirmationRequired` merkir því að beiðnin stóðst athuganirnar og textinn nefnir númer skoðunarinnar (og númer endurskoðunar ef við á). Það tryggir ekki að kallið heppnist: Business Central athugar sjálft uppsetningu, heimildir og birgðir þegar kallið keyrir og getur enn hafnað því.

Höfnun er tegundarbundin (`code`, `parameter`, `expected`, `nextStep`): `MissingParameter` fyrir vantandi eða ógilt `inspectionSystemId` eða vantandi `destinationLocationCode`, `InvalidParameter` fyrir `confirm`, síusetningafræði, magn eða grunn, `UnknownParameter`, `RecordNotFound` fyrir óþekkta skoðun og `PreconditionFailed` þegar magn skoðunar er núll eða `quantity` sem er sent er meira en skoðað magn og, með `parameter` = `destinationBinCode`, `PreconditionFailed` fyrir áfangastað sem getur ekki tekið við hólfi og `RecordNotFound` fyrir hólf sem er ekki til þar.

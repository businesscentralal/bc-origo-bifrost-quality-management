# Quality.Disposition.MoveInventory

Flytur fallið eða staðist magn tiltekinnar skoðunar með stöðluðu ráðstöfunarviðmóti gæðastjórnunar Microsoft. Stofnar endurflokkunarlínur vöru eða vöruhúss, innri flutninga eða línur vinnublaðs flutnings. `postImmediately=true` bókar endurflokkun strax. Vinnublað og innri flutningur undirbúa eingöngu.

Auðkenndu nákvæma skoðun, ásamt endurskoðun hennar, með `inspectionSystemId`. Sendu `quantityBasis` (`failed` eða `passed`), `method` (`automatic`, `itemReclassification`, `warehouseReclassification`, `movementWorksheet`, `internalMovement`), birgðageymslu og/eða hólf á áfangastað og `confirm=true`. Valfrjálsir nákvæmir kóðar `sourceLocationCode` (10 stafir) og `sourceBinCode` (20) takmarka staðlað val uppruna; síusegðum er hafnað. Mörk áfangastaðar eru 10 og 20 stafir. Óþekktum lyklum, ranglega sniðnum gildum og færibreytum sem vantar er hafnað áður en flutningur hefst. Sjálfgefið gildi `postImmediately` er false.

Kallandi þarf `BIFROST QM Full ori` og staðlaðar heimildir Microsoft fyrir valda birgðaaðgerð. Full hlutverkið inniheldur heimildir Microsoft `QltyMgmt - Inspector`; aðrar birgðaheimildir eru ekki auknar. Microsoft staðfestir birgðir, geymslur, hólf og uppsetningu flutnings. Staðist eða fallið magn skoðunar verður að vera jákvætt. Hjálparsamningurinn lýsir nákvæmum svarreitum.

Aðgerðin er **ekki ídempótent**. Endurtekin beiðni sem aðeins undirbýr línur bætir við öðrum flutningi. Bókaðar færslur hafa áhrif á birgðir og kallið afturkallar þær ekki.

**Bókað kall er ekki bókað tvisvar.** Með `postImmediately: true` skráir appið bókunina. Sama kalli fyrir sömu skoðun (sami magngrunnur og magn, aðferð, uppruni og móttaka) er hafnað með `PreconditionFailed` á `inspectionSystemId`; skeytið segir hvenær það var bókað og ekkert breytist, svo kallandi sem missti svarið getur sent kallið aftur. `confirm` og `expectedCount` teljast ekki með. Kall með öðrum uppruna, móttöku, magni eða aðferð er bókað. Til að flytja sama magn á sama hátt aftur skal bóka það í endurflokkunarbók birgða í Business Central. Bókanir sem voru gerðar fyrir þessa útgáfu eru ekki skráðar.

Venjuleg gæðabókun Microsoft staðfestir fyrir hverja línu. Viðbótin bindur staðlaða bókun vöru eða vöruhúss með bældri staðfestingu og bannar beinar staðfestingar meðan ráðstöfun stendur. Viðskiptahöfnun bakfærir stofnun lína og bókun saman. Venjuleg heppnuð keyrsla staðfestir einangraða færslu einu sinni. Með `Omit Commit` ber kallandi viðbót ábyrgð á færslu og bakfærslu. Engu ástandi prufu, leyfis, samþykkis eða ytri þjónustu er breytt.

Foundation notar einnig staðlaða forskoðun óafturkræfra aðgerða: sendu `expectedCount=1` fyrir eina skoðun. Röngum fjölda er hafnað áður en flutningur hefst. Þetta kemur ekki í stað `confirm=true`.

Ef `inspectionSystemId` vantar, er tómt, er ekki texti, er gallað eða er núll-GUID er svarað með `MissingParameter`, `parameter=inspectionSystemId` og þýddri `nextStep` leiðbeiningu um hvernig á að lesa SystemId skoðunar. Enginn flutningur er stofnaður.

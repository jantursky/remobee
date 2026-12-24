/// The apps RemoBee can start. Their ids come from community lists and may differ between TVs.
public enum TVApp: String, CaseIterable, Sendable {
    case netflix = "Netflix"
    case youTube = "YouTube"
    case primeVideo = "Prime Video"
    case disneyPlus = "Disney+"
    case spotify = "Spotify"
    case appleTV = "Apple TV"
    case max = "Max"
    case skyShowtime = "SkyShowtime"
    case voyoSK = "Voyo SK"
    case voyoCZ = "Voyo CZ"
    case primaPlus = "Prima+"
    case ivysilani = "iVysílání ČT"
    case jojPlay = "JOJ Play"
    case rakutenTV = "Rakuten TV"
    case canalPlus = "CANAL+"
    case mubi = "MUBI"
    case crunchyroll = "Crunchyroll"
    case paramountPlus = "Paramount+"
    case plex = "Plex"
    case emby = "Emby"
    case stremio = "Stremio"
    case viaplay = "Viaplay"
    case pickbox = "Pickbox NOW"
    case plutoTV = "Pluto TV"
    case youTubeKids = "YouTube Kids"
    case o2TVSK = "O2 TV SK"
    case magioTV = "Magio TV"
    case antikTV = "Antik TV"
    case skylinkSK = "Skylink SK"
    case skylinkCZ = "Skylink CZ"
    case lepsiTV = "Lepší.TV"
    case sweetTV = "SWEET.TV"
    case telly = "Telly"
    case sledovaniTV = "SledovaniTV"
    case fourKaTV = "4KA TV"
    case orangeTV = "Orange TV"
    case kuki = "Kuki"
    case dw = "DW"
    case arte = "ARTE"
    case seznam = "Seznam.cz"
    case appleMusic = "Apple Music"
    case deezer = "Deezer"
    case tidal = "TIDAL"
    case amazonMusic = "Amazon Music"
    case radioExpres = "Rádio Expres"
    case dazn = "DAZN"
    case fifaPlus = "FIFA+"
    case redBullTV = "Red Bull TV"
    case ufc = "UFC"
    case twitch = "Twitch"
    case tikTok = "TikTok"
    case xbox = "Xbox"
    case steamLink = "Steam Link"
    case googleMeet = "Google Meet"
    case internet = "Internet"
    case gallery = "Gallery"
    case cdaPremium = "CDA Premium"
    case angelStudios = "Angel Studios"
    case broadwayhd = "BroadwayHD"
    case cinemember = "CineMember"
    case curiositystream = "CuriosityStream"
    case docubay = "DocuBay"
    case dramox = "Dramox"
    case ecoflix = "Ecoflix"
    case ertflix = "ERTFLIX"
    case exxen = "EXXEN"
    case filmboxPlus = "FilmBox+"
    case filmzie = "Filmzie"
    case fawesome = "Fawesome"
    case hayu = "Hayu"
    case historyHit = "History Hit"
    case hiYAH = "Hi-YAH!"
    case hoichoi = "Hoichoi"
    case iflix = "iflix"
    case iqiyi = "iQIYI"
    case ivi = "ivi"
    case iwanttfc = "iWantTFC"
    case justwatch = "JustWatch"
    case kanopy = "Kanopy"
    case kocowaPlus = "KOCOWA+"
    case kviffTV = "KVIFF.TV"
    case lacollection = "laCollection"
    case magellantv = "MagellanTV"
    case megogo = "MEGOGO"
    case mgmROAR = "MGM ROAR"
    case marvel = "Marvel"
    case marqueeTV = "Marquee TV"
    case metOpera = "Met Opera"
    case molotov = "Molotov"
    case movistarPlusPlus = "Movistar Plus+"
    case nebula = "Nebula"
    case nlziet = "NLZIET"
    case ollTV = "OLL.TV"
    case pantaflix = "PANTAFLIX"
    case passionflix = "Passionflix"
    case pavilionPlus = "Pavilion+"
    case playerPl = "Player.pl"
    case puhutv = "puhutv"
    case redCoralUniverse = "Red Coral Universe"
    case rumble = "Rumble"
    case rtbfAuvio = "RTBF Auvio"
    case rtpPlay = "RTP Play"
    case rtvePlayPlus = "RTVE Play+"
    case shahid = "SHAHID"
    case shemaroome = "ShemarooMe"
    case showmax = "Showmax"
    case sunNXT = "Sun NXT"
    case tabii = "tabii"
    case teatrix = "TEATRIX"
    case theExplorers = "The Explorers"
    case thunderflix = "Thunderflix"
    case unreel = "Unreel"
    case vidio = "Vidio"
    case vieon = "VieON"
    case viki = "Viki"
    case vrtMAX = "VRT MAX"
    case wetv = "WeTV"
    case wowPresentsPlus = "WOW Presents Plus"
    case dryBarComedy = "Dry Bar Comedy"
    case failarmy = "FailArmy"
    case gain = "Gain"
    case atresplayer = "atresplayer"
    case mytvSUPER = "myTV SUPER"
    case youkuTV = "YOUKU TV"
    case chorki = "Chorki"
    case aha = "aha"
    case watchIT = "WATCH IT"
    case coolSchool = "Cool School"
    case tivify = "Tivify"
    case afreecatv = "AfreecaTV"
    case tvnPass = "TVN Pass"
    case pilotWP = "Pilot WP"
    case wedotv = "Wedotv"
    case berlinPhil = "Berlin Phil"
    case ntAtHome = "NT at Home"
    case symphonyLive = "Symphony.live"
    case seattleSymphonyPlus = "Seattle Symphony+"
    case stage24 = "Stage24"
    case europeanFilmAcademy = "European Film Academy"
    case o2TV20 = "O2 TV 2.0"
    case kuki10 = "Kuki 1:0"
    case slovanetTV = "Slovanet TV"
    case app4netTV = "4NET.TV"
    case gonetTV = "GONET.TV"
    case garazTV = "Garáž TV"
    case nejtv = "NejTV"
    case peckaTV = "Pecka.TV"
    case oktagonTV = "Oktagon.TV"
    case tlapnetTV = "Tlapnet TV"
    case podaTV = "PODA TV"
    case vodafoneTV = "Vodafone TV"
    case televizeHned = "Televize Hned"
    case retroMusicTV = "Retro Music TV"
    case evropa2 = "Evropa 2"
    case fajntelka = "FajnTelka"
    case laligaPlus = "LALIGA+"
    case magentaTV = "MAGENTA TV"
    case magentatvApp = "MagentaTV"
    case hdAustria = "HD Austria"
    case rikstv = "RiksTV"
    case go3 = "Go3"
    case tetTVPlus = "Tet TV+"
    case eon = "EON"
    case mojaWebTV = "Moja webTV"
    case mtelTV = "MTEL TV"
    case neterraTV = "NETERRA.TV"
    case yettelTV = "Yettel TV"
    case lrt = "LRT"
    case lrtEpika = "LRT Epika"
    case m3Hu = "M3.hu"
    case tvVLAANDEREN = "TV VLAANDEREN"
    case tv5mondeplus = "TV5MONDEplus"
    case france24 = "France 24"
    case tg4 = "TG4"
    case eitb = "EITB"
    case sx3 = "SX3"
    case laXarxaPlus = "La Xarxa+"
    case app3cat = "3Cat"
    case sabcPlus = "SABC+"
    case cna = "CNA"
    case awaan = "Awaan"
    case alJadeedTV = "Al Jadeed TV"
    case royaTV = "Roya TV"
    case almashhad = "AlMashhad"
    case cbs = "Cbs"
    case t2TV = "T-2 TV"
    case youtv = "youtv"
    case zeentv = "ZeenTV"
    case yupptv = "YuppTV"
    case jadootv = "JadooTV"
    case catholictv = "CatholicTV"
    case daystarTV = "Daystar TV"
    case godTV = "GOD TV"
    case telepace = "Telepace"
    case hopemedia = "HopeMedia"
    case freeClassicMovies = "Free Classic Movies"
    case bloomberg = "Bloomberg"
    case gbNews = "GB News"
    case news18 = "News18"
    case i24news = "i24NEWS"
    case skyNewsArabia = "Sky News Arabia"
    case rfeRL = "RFE/RL"
    case voaPlus = "VOA+"
    case rfaPlus = "RFA+"
    case alephnews = "AlephNews"
    case nyseTV = "NYSE TV"
    case theWeatherNetwork = "The Weather Network"
    case weather = "Weather"
    case meteonewsTV = "Meteonews TV"
    case theManilaTimes = "The Manila Times"
    case wion = "WION"
    case noticiasCaracol = "Noticias Caracol"
    case bundestag = "Bundestag"
    case idnesCz = "iDNES.cz"
    case lidovkyCz = "Lidovky.cz"
    case bmc = "BMC"
    case expres = "Expres"
    case irozhlas = "iRozhlas"
    case editorji = "editorji"
    case mytunerRadio = "myTuner Radio"
    case stingrayKaraoke = "Stingray Karaoke"
    case qelloConcerts = "Qello Concerts"
    case mujrozhlas = "mujRozhlas"
    case frekvence1 = "Frekvence 1"
    case hotelradioFm = "hotelradio.fm"
    case coffeeJazz = "Coffee Jazz"
    case jazzLive = "Jazz Live"
    case gamazda = "Gamazda"
    case sheetMusicBoss = "Sheet Music Boss"
    case mp3quran = "Mp3Quran"
    case radioJavan = "Radio Javan"
    case radioMaria = "Radio Maria"
    case loveFM = "Love FM"
    case radioESKA = "Radio ESKA"
    case eskaROCK = "Eska ROCK"
    case voxFM = "VOX FM"
    case realMusicTV = "Real Music TV"
    case weplayMusic = "Weplay Music"
    case kAraoke = "K-araoke"
    case flosports = "FloSports"
    case gaago = "GAAGO"
    case kicker = "kicker"
    case mlb = "MLB"
    case livGolfPlus = "LIV Golf+"
    case onefootball = "OneFootball"
    case trillertv = "TrillerTV"
    case euroleagueTV = "Euroleague TV"
    case tennisTV = "Tennis TV"
    case wwe = "WWE"
    case watchwpt = "WatchWPT"
    case discGolfNetwork = "Disc Golf Network"
    case flexit = "FlexIt"
    case fiit = "Fiit"
    case lesMILLSPlus = "LES MILLS+"
    case yogaworks = "YogaWorks"
    case form = "FORM"
    case ddpy = "DDPY"
    case fitshaker = "Fitshaker"
    case f45Training = "F45 Training"
    case mtntough = "MTNTOUGH"
    case fitfusion = "FitFusion"
    case stayHomeFitness = "Stay Home Fitness"
    case technogym = "Technogym"
    case bodybox = "BodyBox"
    case bnxtTV = "BNXT TV"
    case basquetPass = "Basquet Pass"
    case nzrPlus = "NZR+"
    case racingamericaTv = "RacingAmerica.tv"
    case rallyTV = "Rally TV"
    case dirtvision = "DIRTVision"
    case supermotocross = "SuperMotocross"
    case mutv = "MUTV"
    case manCity = "Man City"
    case eintrachtFrankfurt = "Eintracht Frankfurt"
    case barcaONE = "Barça ONE"
    case lazioTV = "Lazio TV"
    case spfcPlay = "SPFC Play"
    case spursTV = "Spurs TV"
    case vivoAzzurro = "Vivo Azzurro"
    case uclTV = "UCL TV"
    case ekstraklasaTV = "Ekstraklasa TV"
    case kanalSportowy = "Kanał Sportowy"
    case cowboyChannel = "Cowboy Channel"
    case clipmyhorse = "ClipMyHorse"
    case horseAndCountry = "Horse and Country"
    case rfdTV = "RFD-TV"
    case theRugbyNetwork = "The Rugby Network"
    case primeFight = "Prime Fight"
    case myoutdoortv = "MyOutdoorTV"
    case fishingTV = "Fishing TV"
    case mossyOakGO = "Mossy Oak GO"
    case uhunt = "Uhunt"
    case waypointTV = "Waypoint TV"
    case wildTVPlus = "Wild TV+"
    case motorvision = "Motorvision"
    case porscheTV = "Porsche TV"
    case autoAllstars = "Auto Allstars"
    case highOctane = "High Octane"
    case akcTV = "AKC.TV"
    case estadioTNT = "Estadio TNT"
    case pohadky = "Pohádky"
    case dinotv = "DinoTV"
    case dogworld = "DogWorld"
    case kidjo = "Kidjo"
    case toonGoggles = "Toon Goggles"
    case kitoons = "Kitoons"
    case zoomi = "Zoomi"
    case kidzBOPPlus = "KIDZ BOP+"
    case cosmicKids = "Cosmic Kids"
    case loolooKids = "LooLoo Kids"
    case babyHazel = "Baby Hazel"
    case bobTheTrain = "Bob the Train"
    case omNomAdventures = "Om Nom Adventures"
    case learnWithOmNom = "Learn with Om Nom"
    case theKidsChannel = "The Kids Channel"
    case daVinci = "Da Vinci"
    case youkid = "Youkid"
    case zouzounia = "Zouzounia"
    case toyStories = "Toy Stories"
    case smartthings = "SmartThings"
    case eManual = "e-Manual"
    case bixby = "Bixby"
    case speedTest = "Speed Test"
    case privacyChoices = "Privacy Choices"
    case userGuide = "User Guide"
    case airbeamtv = "AirBeamTV"
    case mirrormeister = "MirrorMeister"
    case tvCast = "TV Cast"
    case webVideoCaster = "Web Video Caster"
    case partymeister = "PartyMeister"
    case mediaStationX = "Media Station X"
    case putIo = "put.io"
    case streamlabs = "Streamlabs"
    case artcast = "Artcast"
    case artstream = "Artstream"
    case niioArt = "Niio Art"
    case nftGallery = "NFT Gallery"
    case windowsight = "WindowSight"
    case aquarium = "Aquarium"
    case fireplace = "Fireplace"
    case beach = "Beach"
    case nature = "Nature"
    case waterfall = "Waterfall"
    case forest = "Forest"
    case sea = "Sea"
    case app4kScreensavers = "4K Screensavers"
    case natureRelaxation = "Nature Relaxation"
    case feratelWebcams = "feratel webcams"
    case runScenery = "Run Scenery"
    case walksAroundBritain = "Walks Around Britain"
    case fashionNews = "Fashion News"
    case fashiontvPlus = "FashionTV+"
    case giallozafferano = "GialloZafferano"
    case medcram = "MedCram"
    case eyecharts = "EyeCharts"
    case mySigningTime = "My Signing Time"

    /// Application ids differ between model years, so they are tried in order.
    var identifiers: [String] {
        switch self {
        case .netflix: ["3201907018807", "11101200001"]
        case .youTube: ["111299001912"]
        case .primeVideo: ["3201910019365", "3201512006785"]
        case .disneyPlus: ["3201901017640", "3202009021709", "3202204027038"]
        case .spotify: ["3201606009684"]
        case .appleTV: ["3201807016597"]
        case .max: ["3202301029760", "3201601007230"]
        case .skyShowtime: ["3202208028071"]
        case .voyoSK: ["111299002227"]
        case .voyoCZ: ["111299001011"]
        case .primaPlus: ["3202112026016"]
        case .ivysilani: ["3202207027970"]
        case .jojPlay: ["3202112026134"]
        case .rakutenTV: ["3201511006428"]
        case .canalPlus: ["3202203026693"]
        case .mubi: ["111399002178"]
        case .crunchyroll: ["3202302030097"]
        case .paramountPlus: ["3202110025305", "3201710014981"]
        case .plex: ["3201512006963"]
        case .emby: ["3201606009872"]
        case .stremio: ["3202306031311"]
        case .viaplay: ["11111300404"]
        case .pickbox: ["3202010022057"]
        case .plutoTV: ["3201808016802"]
        case .youTubeKids: ["3201611010983"]
        case .o2TVSK: ["3202001020020"]
        case .magioTV: ["3201908018932"]
        case .antikTV: ["3201910019310"]
        case .skylinkSK: ["3201803015870"]
        case .skylinkCZ: ["3201803015868"]
        case .lepsiTV: ["3201702011878"]
        case .sweetTV: ["3201706012507"]
        case .telly: ["3201805016238"]
        case .sledovaniTV: ["3202002020141"]
        case .fourKaTV: ["3202012022373"]
        case .orangeTV: ["3201909019282"]
        case .kuki: ["3201906018614"]
        case .dw: ["3202407036185"]
        case .arte: ["3202011022316"]
        case .seznam: ["111199000047"]
        case .appleMusic: ["3201908019041"]
        case .deezer: ["3201608010191"]
        case .tidal: ["3201805016367"]
        case .amazonMusic: ["3201710014874"]
        case .radioExpres: ["3201602007843"]
        case .dazn: ["3201806016390"]
        case .fifaPlus: ["3202305030979"]
        case .redBullTV: ["3201602007756"]
        case .ufc: ["111199000333"]
        case .twitch: ["3202203026841"]
        case .tikTok: ["3202008021577"]
        case .xbox: ["3202203026799"]
        case .steamLink: ["3201702011851"]
        case .googleMeet: ["3202008021439"]
        case .internet: ["org.tizen.browser", "3201907018784", "3202010022079"]
        case .gallery: ["3201710015037"]
        case .cdaPremium: ["3202104023433"]
        case .angelStudios: ["3202301029692"]
        case .broadwayhd: ["3202311032929"]
        case .cinemember: ["3202002020146"]
        case .curiositystream: ["3201705012304"]
        case .docubay: ["3201912019850"]
        case .dramox: ["3202011022328"]
        case .ecoflix: ["3202402034194"]
        case .ertflix: ["3202008021483"]
        case .exxen: ["3202107024440"]
        case .filmboxPlus: ["3202102022896"]
        case .filmzie: ["3202006020943"]
        case .fawesome: ["3202008021603"]
        case .hayu: ["3201806016381"]
        case .historyHit: ["3202106023959"]
        case .hiYAH: ["3202302030167"]
        case .hoichoi: ["3202002020145"]
        case .iflix: ["3202208028313"]
        case .iqiyi: ["3202006020934"]
        case .ivi: ["3201707014446"]
        case .iwanttfc: ["3201910019513"]
        case .justwatch: ["3202009021830"]
        case .kanopy: ["3201812017444"]
        case .kocowaPlus: ["3202312033218"]
        case .kviffTV: ["3202301029821"]
        case .lacollection: ["3202204027182"]
        case .magellantv: ["3201909019256"]
        case .megogo: ["3201505002589"]
        case .mgmROAR: ["3202206027623"]
        case .marvel: ["3202009021792"]
        case .marqueeTV: ["3202306031258"]
        case .metOpera: ["3201504002232"]
        case .molotov: ["3201611011210"]
        case .movistarPlusPlus: ["141199000051"]
        case .nebula: ["3202303030290"]
        case .nlziet: ["3202012022421"]
        case .ollTV: ["3201602007702"]
        case .pantaflix: ["3201707014417"]
        case .passionflix: ["3201708014625"]
        case .pavilionPlus: ["3202303030516"]
        case .playerPl: ["3201508004642"]
        case .puhutv: ["3201702011738"]
        case .redCoralUniverse: ["3202311033093"]
        case .rumble: ["3202305030991"]
        case .rtbfAuvio: ["3202208028177"]
        case .rtpPlay: ["3202003020324"]
        case .rtvePlayPlus: ["3202210028799"]
        case .shahid: ["111477000821"]
        case .shemaroome: ["3202009021756"]
        case .showmax: ["3202307031598"]
        case .sunNXT: ["3201705012342"]
        case .tabii: ["3202302029890"]
        case .teatrix: ["3201705012276"]
        case .theExplorers: ["3201907018740"]
        case .thunderflix: ["3202302030182"]
        case .unreel: ["3202210028695"]
        case .vidio: ["3201903017967"]
        case .vieon: ["3201812017388"]
        case .viki: ["3202207027995"]
        case .vrtMAX: ["3202206027710"]
        case .wetv: ["3202208028312"]
        case .wowPresentsPlus: ["3202105023852"]
        case .dryBarComedy: ["3202105023660"]
        case .failarmy: ["3202204027167"]
        case .gain: ["3202105023711"]
        case .atresplayer: ["11101300901"]
        case .mytvSUPER: ["3202208028269"]
        case .youkuTV: ["3202312033277"]
        case .chorki: ["3202101022722"]
        case .aha: ["3202003020459"]
        case .watchIT: ["3202001019931"]
        case .coolSchool: ["3202012022422"]
        case .tivify: ["3202103023117"]
        case .afreecatv: ["3202008021505"]
        case .tvnPass: ["3202307031583"]
        case .pilotWP: ["3201912019874"]
        case .wedotv: ["3202204027073"]
        case .berlinPhil: ["111199000385"]
        case .ntAtHome: ["3202108024640"]
        case .symphonyLive: ["3202206027741"]
        case .seattleSymphonyPlus: ["3202209028514"]
        case .stage24: ["3202312033440"]
        case .europeanFilmAcademy: ["3202312033275"]
        case .o2TV20: ["3202206027725"]
        case .kuki10: ["3201601007583"]
        case .slovanetTV: ["3202206027663"]
        case .app4netTV: ["3201712015331"]
        case .gonetTV: ["3202009021713"]
        case .garazTV: ["3202208028262"]
        case .nejtv: ["3202010022106"]
        case .peckaTV: ["3202404035022"]
        case .oktagonTV: ["3202111025609"]
        case .tlapnetTV: ["3202310032604"]
        case .podaTV: ["3202205027324"]
        case .vodafoneTV: ["3202201026338"]
        case .televizeHned: ["3202206027645"]
        case .retroMusicTV: ["3201912019798", "3202402034116"]
        case .evropa2: ["111199001052"]
        case .fajntelka: ["3202210028681"]
        case .laligaPlus: ["3201808016753"]
        case .magentaTV: ["3201910019356"]
        case .magentatvApp: ["3202307031625"]
        case .hdAustria: ["3201803016013"]
        case .rikstv: ["3202009021664"]
        case .go3: ["3202204027283"]
        case .tetTVPlus: ["3201701011479"]
        case .eon: ["3201704012154"]
        case .mojaWebTV: ["3201903017957"]
        case .mtelTV: ["3201705012325"]
        case .neterraTV: ["3201911019611"]
        case .yettelTV: ["3202210028815"]
        case .lrt: ["3202212029564"]
        case .lrtEpika: ["3202305031076"]
        case .m3Hu: ["3201906018620"]
        case .tvVLAANDEREN: ["3201804016164"]
        case .tv5mondeplus: ["3202011022322"]
        case .france24: ["3202104023386"]
        case .tg4: ["3202011022335"]
        case .eitb: ["3201802015746"]
        case .sx3: ["3201807016684"]
        case .laXarxaPlus: ["3202211029011"]
        case .app3cat: ["3201902017785"]
        case .sabcPlus: ["3202405035379"]
        case .cna: ["111477000321"]
        case .awaan: ["3201607010180"]
        case .alJadeedTV: ["3202310032591"]
        case .royaTV: ["3201901017779"]
        case .almashhad: ["3202301029841"]
        case .cbs: ["3202009021819"]
        case .t2TV: ["3201810017116"]
        case .youtv: ["3202008021494"]
        case .zeentv: ["3202404035123"]
        case .yupptv: ["3201601007492"]
        case .jadootv: ["3201803015991"]
        case .catholictv: ["3202203026986", "3202312033504"]
        case .daystarTV: ["3202108024826"]
        case .godTV: ["3202404035099"]
        case .telepace: ["3202109025016"]
        case .hopemedia: ["3202401033882"]
        case .freeClassicMovies: ["3202108024603"]
        case .bloomberg: ["3201412000690"]
        case .gbNews: ["3202206027688"]
        case .news18: ["3202402034208"]
        case .i24news: ["3202403034742"]
        case .skyNewsArabia: ["3201908018930"]
        case .rfeRL: ["3201506003414"]
        case .voaPlus: ["3202102023065"]
        case .rfaPlus: ["3201912019805"]
        case .alephnews: ["3202209028345"]
        case .nyseTV: ["3202406035820"]
        case .theWeatherNetwork: ["3202308031885"]
        case .weather: ["3202010022023"]
        case .meteonewsTV: ["111299000894"]
        case .theManilaTimes: ["3202403034500"]
        case .wion: ["3202010022117"]
        case .noticiasCaracol: ["3202404034930"]
        case .bundestag: ["3202106024063"]
        case .idnesCz: ["121199000488"]
        case .lidovkyCz: ["3201512006922"]
        case .bmc: ["3202404035033"]
        case .expres: ["3201606009662"]
        case .irozhlas: ["3202212029294"]
        case .editorji: ["3202309032523"]
        case .mytunerRadio: ["3201711015226"]
        case .stingrayKaraoke: ["3202207027975"]
        case .qelloConcerts: ["3202212029574"]
        case .mujrozhlas: ["3202206027810"]
        case .frekvence1: ["111199001054"]
        case .hotelradioFm: ["3201601007344"]
        case .coffeeJazz: ["3202112025939"]
        case .jazzLive: ["3202306031276"]
        case .gamazda: ["3202008021540"]
        case .sheetMusicBoss: ["3201906018533"]
        case .mp3quran: ["111399000688"]
        case .radioJavan: ["3202104023363"]
        case .radioMaria: ["3201911019711"]
        case .loveFM: ["3202206027691"]
        case .radioESKA: ["3202306031380"]
        case .eskaROCK: ["3202306031440"]
        case .voxFM: ["3202306031441"]
        case .realMusicTV: ["3202110025333"]
        case .weplayMusic: ["3202204027117"]
        case .kAraoke: ["3202101022762"]
        case .flosports: ["3201909019144"]
        case .gaago: ["3202303030465"]
        case .kicker: ["3202112025982"]
        case .mlb: ["3201603008210"]
        case .livGolfPlus: ["3202303030353"]
        case .onefootball: ["3202211028941"]
        case .trillertv: ["3202012022492"]
        case .euroleagueTV: ["3202110025476"]
        case .tennisTV: ["3202109025083"]
        case .wwe: ["3202306031420"]
        case .watchwpt: ["3202306031344"]
        case .discGolfNetwork: ["3202310032732"]
        case .flexit: ["3202308031904"]
        case .fiit: ["3202106023950"]
        case .lesMILLSPlus: ["3201905018402"]
        case .yogaworks: ["3202304030670"]
        case .form: ["3202306031306"]
        case .ddpy: ["3202207027946"]
        case .fitshaker: ["3202208028097"]
        case .f45Training: ["3202406035772"]
        case .mtntough: ["3202110025264"]
        case .fitfusion: ["3201808016860"]
        case .stayHomeFitness: ["3202007021295"]
        case .technogym: ["3202402034271"]
        case .bodybox: ["3202311032983"]
        case .bnxtTV: ["3202310032581"]
        case .basquetPass: ["3202303030428"]
        case .nzrPlus: ["3202307031713"]
        case .racingamericaTv: ["3202109025071"]
        case .rallyTV: ["3202312033480"]
        case .dirtvision: ["3202106024245"]
        case .supermotocross: ["3202303030357"]
        case .mutv: ["3202206027804"]
        case .manCity: ["3201812017530"]
        case .eintrachtFrankfurt: ["3202406035882"]
        case .barcaONE: ["3202402034101"]
        case .lazioTV: ["3202307031677"]
        case .spfcPlay: ["3202210028699"]
        case .spursTV: ["3202309032513"]
        case .vivoAzzurro: ["3202404034918"]
        case .uclTV: ["3202206027754"]
        case .ekstraklasaTV: ["3202402034286"]
        case .kanalSportowy: ["3202208028174"]
        case .cowboyChannel: ["3202111025826"]
        case .clipmyhorse: ["3202005020849"]
        case .horseAndCountry: ["3202301029681"]
        case .rfdTV: ["3202003020275"]
        case .theRugbyNetwork: ["3202310032785"]
        case .primeFight: ["3202404035000"]
        case .myoutdoortv: ["3201901017691"]
        case .fishingTV: ["3202312033538"]
        case .mossyOakGO: ["3202004020593"]
        case .uhunt: ["3202009021642"]
        case .waypointTV: ["3202301029848"]
        case .wildTVPlus: ["3202109025144"]
        case .motorvision: ["3202009021803"]
        case .porscheTV: ["111399001123"]
        case .autoAllstars: ["3202210028689"]
        case .highOctane: ["3202110025451"]
        case .akcTV: ["3202206027619"]
        case .estadioTNT: ["3201712015454"]
        case .pohadky: ["3201412000711"]
        case .dinotv: ["3202211029135"]
        case .dogworld: ["3202401033630"]
        case .kidjo: ["3202403034650"]
        case .toonGoggles: ["3201510005851"]
        case .kitoons: ["3202106024200"]
        case .zoomi: ["3202103023289"]
        case .kidzBOPPlus: ["3202212029252"]
        case .cosmicKids: ["3202401033748"]
        case .loolooKids: ["3202312033506"]
        case .babyHazel: ["3202107024349"]
        case .bobTheTrain: ["3202107024463"]
        case .omNomAdventures: ["3202007021337"]
        case .learnWithOmNom: ["3202012022445"]
        case .theKidsChannel: ["3202204027181"]
        case .daVinci: ["3202011022213"]
        case .youkid: ["3202207027859"]
        case .zouzounia: ["3202301029801"]
        case .toyStories: ["3202006021131"]
        case .smartthings: ["3202311033054"]
        case .eManual: ["20222100002", "20232100007", "20232100006", "20232100005"]
        case .bixby: ["3202205027543"]
        case .speedTest: ["3202407036256"]
        case .privacyChoices: ["3202001019999"]
        case .userGuide: ["20242100002", "20242100005", "20242100004"]
        case .airbeamtv: ["3201811017268"]
        case .mirrormeister: ["3202006021142"]
        case .tvCast: ["3201503001543"]
        case .webVideoCaster: ["3201906018525"]
        case .partymeister: ["3202207027858"]
        case .mediaStationX: ["3201801015538"]
        case .putIo: ["3201704012271"]
        case .streamlabs: ["3202402034379"]
        case .artcast: ["3202007021408"]
        case .artstream: ["3202112025978"]
        case .niioArt: ["3202009021711"]
        case .nftGallery: ["3202403034795"]
        case .windowsight: ["3202007021402"]
        case .aquarium: ["3202406035889"]
        case .fireplace: ["3202401033927"]
        case .beach: ["3202406035850"]
        case .nature: ["3202406035884"]
        case .waterfall: ["3202409036749"]
        case .forest: ["3202401033662"]
        case .sea: ["3202311032943"]
        case .app4kScreensavers: ["3202305030865"]
        case .natureRelaxation: ["3201909019134"]
        case .feratelWebcams: ["3201711015270"]
        case .runScenery: ["3202303030346"]
        case .walksAroundBritain: ["3202103023096"]
        case .fashionNews: ["3202110025243"]
        case .fashiontvPlus: ["3201711015236"]
        case .giallozafferano: ["3201909019129"]
        case .medcram: ["3202006021075"]
        case .eyecharts: ["3202106023980"]
        case .mySigningTime: ["3202010022067"]
        }
    }
}

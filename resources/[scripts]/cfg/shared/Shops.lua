return {
    Types = {
        {
            id = "digital-den",
            name = "Digital Den",
            inventory = {
                { name = "phone", price = 1000 },
                { name = "sim", price = 50 },
            } 
        },
        {
            id = "ammu-nation",
            name = "Ammu-Nation",
            inventory = {
                { name = "binocular", price = 750 },
                { name = "WEAPON_BAT", price = 50 },
                { name = "WEAPON_BATTLEAXE", price = 300 },
                { name = "WEAPON_CROWBAR", price = 50 },
                { name = "WEAPON_FLARE", price = 30 },
                { name = "WEAPON_FLASHLIGHT", price = 100 },
                { name = "WEAPON_HAMMER", price = 50 },
                { name = "WEAPON_HATCHET", price = 100 },
                { name = "WEAPON_KNIFE", price = 150 },
                { name = "WEAPON_KNUCKLE", price = 50 },
                { name = "WEAPON_MACHETE", price = 150 },
                { name = "WEAPON_WRENCH", price = 100 },
            }
        },
        {
            id = "medical",
            name = "Farmacia",
            inventory = {
                { name = "crutch", price = 150 },
                { name = "wheelchair", price = 350 },
            }
        },
        {
            id = "newspapers",
            name = "Distributore Giornali",
            inventory = {
                { name = "newspaper", price = 50, metadata = {
                    description = "Grau News, 10 Febbraio 2025",
                    link = "https://docs.google.com/document/d/e/2PACX-1vQi--m1wUWg79FdMyz7yTvHUiMOjuNAl00NU6D5blK5r1NtVy5hCCQ_EtiOVyNLZAALGuxrbdReLssS/pub?embedded=true"
                } },
            }
        },
        {
            id = "sprunk",
            name = "Distributore Sprunk",
            inventory = {
                { name = "sprunk", price = 150 },
            }
        },
        {
            id = "cola",
            name = "Distributore Cola",
            inventory = {
                { name = "cola", price = 150 },
            }
        },
        {
            id = "snacks",
            name = "Distributore Snacks",
            inventory = {}
        },
        {
            id = "junk",
            name = "Distributore Junk",
            inventory = {
                { name = "junk", price = 150 },
            }
        },
        {
            id = "cigarettes",
            name = "Distributore Sigarette",
            inventory = {}
        },
        {
            id = "water",
            name = "Distributore Acqua",
            inventory = {
                { name = "water", price = 150 },
            }
        },
        {
            id = "coffee",
            name = "Distributore Caffè",
            inventory = {
                { name = "coffee", price = 150 },
            }
        },
        {
            id = "candies",
            name = "Distributore Caramelle",
            inventory = {}
        },
        {
            id = "hotdog",
            name = "Stand di Hotdog",
            inventory = {
                -- TODO: Aggiungere hotdog
                { name = "cola", price = 150 },
                { name = "sprunk", price = 150 },
                { name = "water", price = 150 },
            }
        },
        {
            id = "burger",
            name = "Stand di Hamburger",
            inventory = {
                { name = "burger", price = 150 },
                { name = "cola", price = 150 },
            }
        },
        {
            id = "food_van_02",
            name = "Stand Cibo",
            inventory = {
                { name = "burger", price = 150 },
                { name = "sprunk", price = 150 },
                { name = "coffee", price = 150 },
            }
        },
        {
            id = "food_van_03",
            name = "Stand Cibo",
            inventory = {
                -- TODO: Aggiungere hotdog
                { name = "burger", price = 150 },
                { name = "sprunk", price = 150 },
                { name = "cola", price = 150 },
                { name = "coffee", price = 150 },
            }
        },
    },
    Models = {
        { id = "newspapers", model = `prop_news_disp_02a` },
        { id = "newspapers", model = `prop_news_disp_02a_s` },
        { id = "newspapers", model = `prop_news_disp_02c` },
        { id = "newspapers", model = `prop_news_disp_05a` },
        { id = "newspapers", model = `prop_news_disp_02e` },
        { id = "newspapers", model = `prop_news_disp_03c` },
        { id = "newspapers", model = `prop_news_disp_06a` },
        { id = "newspapers", model = `prop_news_disp_02d` },
        { id = "newspapers", model = `prop_news_disp_02b` },
        { id = "newspapers", model = `prop_news_disp_01a` },
        { id = "newspapers", model = `prop_news_disp_03a` },
        { id = "newspapers", model = `prop_cs_newspaper` },
        { id = "newspapers", model = `p_cs_newspaper_s` },
        { id = "sprunk", model = `prop_vend_soda_02` },
        { id = "sprunk", model = `v_68_broeknvend` },
        { id = "cola", model = `ch_chint10_vending_smallroom_01` },
        { id = "cola", model = `prop_vend_soda_01` },
        { id = "snacks", model = `prop_vend_snak_01_tu` },
        { id = "snacks", model = `prop_vend_snak_01` },
        { id = "junk", model = `m23_2_prop_m32_vend_drink_01a` },
        { id = "junk", model = `sf_prop_sf_vend_drink_01a` },
        { id = "cigarettes", model = `prop_vend_fags_01` },
        { id = "water", model = `prop_vend_water_01` },
        { id = "coffee", model = `prop_vend_coffe_01` },
        { id = "candies", model = `prop_gumball_01` },
        { id = "candies", model = `prop_gumball_03` },
        { id = "candies", model = `prop_gumball_02` },
    },
    Zones = {
        -- { id = "example", coords = vector3(0.0, 0.0, 0.0), radius = 2.0 },
    }
}
return {
    ["mrpd"] = {
        label = "Mission Row Police Department",
        grades = {
            { label = "Recluta", permissions = {} },
            { label = "Agente", permissions = {} },
            { label = "Agente Esperto", permissions = {} },
            { label = "Sergente", permissions = {} },
            { label = "Ispettore", permissions = {} },
            { label = "Tenente", permissions = {} },
            { label = "Capitano", permissions = {} },
            { label = "Commissario", permissions = {} },
            { label = "Vice Commissario", permissions = { "mrpd.applications" } },
            { label = "Commissario Capo", permissions = { "mrpd.boss", "mrpd.applications" } },
        }
    },
    ["slsc"] = {
        label = "Sheriff Los Santos County",
        grades = {
            { label = "Recluta", permissions = {} },
            { label = "Deputato", permissions = {} },
            { label = "Deputato Esperto", permissions = {} },
            { label = "Sergente", permissions = {} },
            { label = "Tenente", permissions = {} },
            { label = "Capitano", permissions = {} },
            { label = "Comandante", permissions = {} },
            { label = "Vice Sceriffo", permissions = {} },
            { label = "Sceriffo", permissions = { "slsc.applications" } },
            { label = "Sceriffo Capo", permissions = { "slsc.boss", "slsc.applications" } },
        }
    },
    ["phmc"] = {
        label = "Pillbox Hill Medical Center",
        grades = {
            { label = "Studente", permissions = {} },
            { label = "Tirocinante", permissions = {} },
            { label = "Infermiere", permissions = {} },
            { label = "Paramedico", permissions = {} },
            { label = "Dottore", permissions = {} },
            { label = "Chirurgo", permissions = {} },
            { label = "Primario", permissions = {} },
            { label = "Vice Direttore", permissions = { "phmc.applications" } },
            { label = "Direttore", permissions = { "phmc.boss", "phmc.applications" } },
        }
    },
    ["ssmc"] = {
        label = "Sandy Shores Medical Center",
        grades = {
            { label = "Studente", permissions = {} },
            { label = "Tirocinante", permissions = {} },
            { label = "Infermiere", permissions = {} },
            { label = "Paramedico", permissions = {} },
            { label = "Dottore", permissions = {} },
            { label = "Chirurgo", permissions = {} },
            { label = "Primario", permissions = {} },
            { label = "Vice Direttore", permissions = { "ssmc.applications" } },
            { label = "Direttore", permissions = { "ssmc.boss", "ssmc.applications" } },
        }
    },
}
return {
	['money'] = {
		label = 'Money',
	},

	['ticket'] = {
		label = 'Ticket Parcheggio',
		stack = false,
	},

	['badge'] = {
		label = 'Badge',
		stack = false,
		metalDetector = true,
		client = {
			export = 'badges.badge'
		}
	},

	['handcuffs'] = {
		label = 'Manette',
		weight = 400,
		stack = false,
		metalDetector = true,
		client = {
			export = 'handcuffs.handcuffs'
		}
	},

	['keyholder'] = {
		label = 'Portachiavi',
		weight = 0,
		stack = false,
	},

	['vehiclekey'] = {
		label = 'Chiave Veicolo',
		weight = 0,
		stack = false,
		client = {
			export = 'vehicles.vehiclekey'
		}
	},

	['fueltank'] = {
		label = "Tanica per Rifornimento",
		stack = false,
		metalDetector = true,
		client = {
			image = 'weapon_petrolcan.png',
		}
	},
	
	['disabilityticket'] = {
		label = 'Ticket Disabilità',
		stack = false,
	},
	
	['phone'] = { -- TODO: Cambiare immagine
		label = 'Phone',
		weight = 200,
		stack = false,
		metalDetector = true,
		client = {
			export = 'zth_gcphone.phone'
		}
	},

	['sim'] = { -- TODO: Cambiare immagine
		label = 'Sim',
		description = 'Usa per inizializzare',
		stack = false,
		server = {
			export = 'zth_gcphone.sim'
		}
	},

	['binocular'] = {
		label = 'Binocolo',
		weight = 600,
		stack = false,
		metalDetector = true,
		client = {
			export = 'binoculars.binocular',
		}
	},

	['crutch'] = {
		label = 'Stampella',
		weight = 400,
		stack = false,
		metalDetector = true,
		client = {
			export = 'crutches.toggleCrutch',
			remove = function(total)
				if total < 1 then
					pcall(function() return exports.crutches:unequipCrutch() end)
				end
			end
		}
	},

	['wheelchair'] = {
		label = 'Carrozzina',
		weight = 12000,
		stack = false,
		metalDetector = true,
		client = {
			export = 'wheelchairs.wheelchair'
		},
	},

	['outfit'] = {
		label = 'Outfit',
		weight = 1200,
		stack = false,
		client = {
			export = 'players.outfit',
		}
	},

	['newspaper'] = {
		label = 'Giornale',
		weight = 100,
		client = {
			export = 'newspapers.newspaper'
		}
	},

	['burger'] = {
		label = 'Hamburger',
		weight = 300,
		client = {
			-- status = { hunger = 200000 },
			anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
			prop = { model = `prop_cs_burger_01`, pos = vec3(0.02, 0.02, -0.02), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 5000,
		},
	},

	['coffee'] = {
		label = 'Caffè',
		weight = 200,
		client = {
			-- status = { hunger = 200000 },
			anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
			prop = { model = `p_amb_coffeecup_01`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 5000,
		},
	},

	['sprunk'] = {
		label = 'Sprunk',
		weight = 350,
		client = {
			-- status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01b`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 5000,
		}
	},

	['cola'] = {
		label = 'Cola',
		weight = 350,
		client = {
			-- status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 5000,
		}
	},

	['junk'] = {
		label = 'Junk',
		weight = 350,
		client = {
			-- status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `sf_prop_sf_can_01a`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 5000,
		}
	},

	['water'] = {
		label = 'Acqua',
		weight = 350,
		client = {
			-- status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `ba_prop_club_water_bottle`, pos = vec3(0.0, 0.0, -0.05), rot = vec3(5.0, 5.0, -300.0) },
			usetime = 5000,
		}
	},

	-- ['testburger'] = {
	-- 	label = 'Test Burger',
	-- 	weight = 220,
	-- 	degrade = 60,
	-- 	client = {
	-- 		image = 'burger_chicken.png',
	-- 		status = { hunger = 200000 },
	-- 		anim = 'eating',
	-- 		prop = 'burger',
	-- 		usetime = 2500,
	-- 		export = 'ox_inventory_examples.testburger'
	-- 	},
	-- 	server = {
	-- 		export = 'ox_inventory_examples.testburger',
	-- 		test = 'what an amazingly delicious burger, amirite?'
	-- 	},
	-- 	buttons = {
	-- 		{
	-- 			label = 'Lick it',
	-- 			action = function(slot)
	-- 				print('You licked the burger')
	-- 			end
	-- 		},
	-- 		{
	-- 			label = 'Squeeze it',
	-- 			action = function(slot)
	-- 				print('You squeezed the burger :(')
	-- 			end
	-- 		},
	-- 		{
	-- 			label = 'What do you call a vegan burger?',
	-- 			group = 'Hamburger Puns',
	-- 			action = function(slot)
	-- 				print('A misteak.')
	-- 			end
	-- 		},
	-- 		{
	-- 			label = 'What do frogs like to eat with their hamburgers?',
	-- 			group = 'Hamburger Puns',
	-- 			action = function(slot)
	-- 				print('French flies.')
	-- 			end
	-- 		},
	-- 		{
	-- 			label = 'Why were the burger and fries running?',
	-- 			group = 'Hamburger Puns',
	-- 			action = function(slot)
	-- 				print('Because they\'re fast food.')
	-- 			end
	-- 		}
	-- 	},
	-- 	consume = 0.3
	-- },

	-- ['bandage'] = {
	-- 	label = 'Bandage',
	-- 	weight = 115,
	-- 	client = {
	-- 		anim = { dict = 'missheistdockssetup1clipboard@idle_a', clip = 'idle_a', flag = 49 },
	-- 		prop = { model = `prop_rolled_sock_02`, pos = vec3(-0.14, -0.14, -0.08), rot = vec3(-50.0, -50.0, 0.0) },
	-- 		disable = { move = true, car = true, combat = true },
	-- 		usetime = 2500,
	-- 	}
	-- },

	-- ['black_money'] = {
	-- 	label = 'Dirty Money',
	-- },

	-- ['burger'] = {
	-- 	label = 'Burger',
	-- 	weight = 220,
	-- 	client = {
	-- 		status = { hunger = 200000 },
	-- 		anim = 'eating',
	-- 		prop = 'burger',
	-- 		usetime = 2500,
	-- 		notification = 'You ate a delicious burger'
	-- 	},
	-- },

	-- ['sprunk'] = {
	-- 	label = 'Sprunk',
	-- 	weight = 350,
	-- 	client = {
	-- 		status = { thirst = 200000 },
	-- 		anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
	-- 		prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
	-- 		usetime = 2500,
	-- 		notification = 'You quenched your thirst with a sprunk'
	-- 	}
	-- },

	-- ['parachute'] = {
	-- 	label = 'Parachute',
	-- 	weight = 8000,
	-- 	stack = false,
	-- 	client = {
	-- 		anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
	-- 		usetime = 1500
	-- 	}
	-- },

	-- ['garbage'] = {
	-- 	label = 'Garbage',
	-- },

	-- ['paperbag'] = {
	-- 	label = 'Paper Bag',
	-- 	weight = 1,
	-- 	stack = false,
	-- 	close = false,
	-- 	consume = 0
	-- },

	-- ['identification'] = {
	-- 	label = 'Identification',
	-- 	client = {
	-- 		image = 'card_id.png'
	-- 	}
	-- },

	-- ['panties'] = {
	-- 	label = 'Knickers',
	-- 	weight = 10,
	-- 	consume = 0,
	-- 	client = {
	-- 		status = { thirst = -100000, stress = -25000 },
	-- 		anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
	-- 		prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
	-- 		usetime = 2500,
	-- 	}
	-- },

	-- ['lockpick'] = {
	-- 	label = 'Lockpick',
	-- 	weight = 160,
	-- },

	-- ['mustard'] = {
	-- 	label = 'Mustard',
	-- 	weight = 500,
	-- 	client = {
	-- 		status = { hunger = 25000, thirst = 25000 },
	-- 		anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
	-- 		prop = { model = `prop_food_mustard`, pos = vec3(0.01, 0.0, -0.07), rot = vec3(1.0, 1.0, -1.5) },
	-- 		usetime = 2500,
	-- 		notification = 'You.. drank mustard'
	-- 	}
	-- },

	-- ['water'] = {
	-- 	label = 'Water',
	-- 	weight = 500,
	-- 	client = {
	-- 		status = { thirst = 200000 },
	-- 		anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
	-- 		prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
	-- 		usetime = 2500,
	-- 		cancel = true,
	-- 		notification = 'You drank some refreshing water'
	-- 	}
	-- },

	-- ['radio'] = {
	-- 	label = 'Radio',
	-- 	weight = 1000,
	-- 	stack = false,
	-- 	allowArmed = true
	-- },

	-- ['armour'] = {
	-- 	label = 'Bulletproof Vest',
	-- 	weight = 3000,
	-- 	stack = false,
	-- 	client = {
	-- 		anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
	-- 		usetime = 3500
	-- 	}
	-- },

	-- ['clothing'] = {
	-- 	label = 'Clothing',
	-- 	consume = 0,
	-- },

	-- ['mastercard'] = {
	-- 	label = 'Fleeca Card',
	-- 	stack = false,
	-- 	weight = 10,
	-- 	client = {
	-- 		image = 'card_bank.png'
	-- 	}
	-- },

	-- ['scrapmetal'] = {
	-- 	label = 'Scrap Metal',
	-- 	weight = 80,
	-- },
}

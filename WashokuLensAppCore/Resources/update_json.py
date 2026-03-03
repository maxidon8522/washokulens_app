import json

with open("WashokuData.json", "r") as f:
    data = json.load(f)

# Add new sources if needed
new_sources = [
    {
        "id": "src_wagashi_art",
        "citation": "Kondo, T. (2018). The Art of Wagashi. Kyoto Traditional Confectionery.",
        "type": "book"
    },
    {
        "id": "src_meat_history",
        "citation": "Ishige, N. (2001). The History and Culture of Japanese Food. Kegan Paul.",
        "type": "book"
    },
    {
        "id": "src_yakitori_culture",
        "citation": "Ono, T. (2011). Japanese Soul Cooking. Ten Speed Press.",
        "type": "book"
    }
]

# Ensure no duplicate source IDs
existing_source_ids = {s['id'] for s in data['sources']}
for src in new_sources:
    if src['id'] not in existing_source_ids:
        data['sources'].append(src)

new_categories = [
    {
      "id": "sukiyaki",
      "displayName": "Sukiyaki",
      "pronunciation": "すきやき (soo-kee-yah-kee)",
      "emoji": "🍲",
      "cards": {
        "how": {
          "title": "How to Eat Sukiyaki",
          "culturalDisclaimer": "Kansai (Osaka/Kyoto) and Kanto (Tokyo) styles differ slightly in cooking order, but the eating method is similar.",
          "sourceID": "src_meat_history",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Beat the raw egg in your small bowl before taking meat from the pot.",
              "why": "The raw egg cools the piping-hot meat so it doesn't burn your mouth, while adding a rich, creamy coating that balances the strong sweet-soy broth."
            },
            {
              "instruction": "Dip the cooked meat and vegetables into the beaten egg and eat.",
              "why": "Japan has strict safety standards for eating raw eggs (tamago kake gohan, etc.). It’s a signature part of the sukiyaki experience."
            },
            {
              "instruction": "Don't cook the shirataki (clear noodles) right next to the beef.",
              "why": "Calcium in the noodles can make the beef slightly tougher. Keep them on opposite sides of the pot."
            }
          ],
          "doNot": "Don't drink the sukiyaki broth (warishita). Unlike ramen or nabe soups, it's a cooking liquid and is much too salty and sweet to drink."
        },
        "story": {
          "title": "The Story Behind Sukiyaki",
          "body": "For centuries, deeply ingrained Buddhist beliefs in Japan meant eating the meat of four-legged animals was largely banned. This changed dramatically in the late 19th century during the Meiji Restoration, when the Emperor publicly ate beef to encourage Westernization. Sukiyaki was born as a way to make unfamiliar beef palatable to Japanese tastes by cooking it in familiar soy sauce and sugar. Eating 'gyu-nabe' (beef pot) became the ultimate symbol of 'Bunmei Kaika' — civilization and enlightenment.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Enlightenment",
              "emoji": "💡",
              "meaning": "In the Meiji period, eating sukiyaki was seen as a marker of a modern, civilized person who embraced Japan's new era.",
              "sourceID": "src_meat_history"
            },
            {
              "keyword": "Harmony",
              "emoji": "🔄",
              "meaning": "Sukiyaki harmoniously blends a foreign ingredient (beef) with traditional Japanese seasonings (soy sauce, mirin, sake).",
              "sourceID": "src_japanese_cuisine"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "varies",
          "orderingTip": "At traditional restaurants, a server (nakai-san) will often cook the first batch for you in your room to show you the perfect timing.",
          "flavorTwist": "If you don't like raw egg, you can totally skip it! Just eat it straight from the pot.",
          "phrases": [
            {
              "phrase": "Tamago no okawari onegaishimasu",
              "meaning": "Could I have another egg, please?"
            },
            {
              "phrase": "Shime wa udon de",
              "meaning": "I'll finish the meal with udon noodles"
            }
          ],
          "nextTimeTip": "Try the 'shime' (finishing course) by adding udon noodles to the leftover flavorful broth.",
          "respectfulFallback": "Could you show me how to cook the first piece?"
        }
      }
    },
    {
      "id": "shabushabu",
      "displayName": "Shabu-shabu",
      "pronunciation": "しゃぶしゃぶ (shah-boo-shah-boo)",
      "emoji": "🥢",
      "cards": {
        "how": {
          "title": "How to Eat Shabu-shabu",
          "culturalDisclaimer": "This is a communal dining experience. Enjoying the meal together is the most important etiquette.",
          "sourceID": "src_japanese_cuisine",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Swish a thin slice of meat back and forth in the hot broth a few times.",
              "why": "The dish gets its name from 'shabu-shabu', the onomatopoeic sound of meat swishing in water. It only takes a few seconds to cook."
            },
            {
              "instruction": "Don't let the meat go! Hold it with your chopsticks while cooking.",
              "why": "If you drop thin slices of beef in the boiling broth and leave them, they overcook quickly and become tough."
            },
            {
              "instruction": "Skim the foam (aku) off the top of the broth occasionally.",
              "why": "As meat cooks, impurities create foam. Removing it keeps the broth clear and prevents a bitter taste from clinging to the next meat."
            }
          ],
          "doNot": "Don't put all the meat in at once. Shabu-shabu is about cooking and eating piece by piece at a slow, enjoyable pace."
        },
        "story": {
          "title": "The Story Behind Shabu-shabu",
          "body": "Shabu-shabu is relatively modern, originating in a restaurant in Osaka in 1952. It was inspired by a Chinese dish called 'shuan yangrou' (instant-boiled mutton), but adapted for Japanese preferences using thinly sliced beef and milder kelp broth (kombu dashi). Unlike sukiyaki which is rich and sweet, shabu-shabu is focused on extracting excess fat from the meat through boiling, making it a very healthy, light meal. It represents the Japanese love of extracting the pure, unadulterated flavor of high-quality ingredients.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Communal Dining",
              "emoji": "🤝",
              "meaning": "Gathering around a single pot and watching each other cook builds social bonds. It's an intimate act of sharing.",
              "sourceID": "src_japanese_cuisine"
            },
            {
              "keyword": "Purity",
              "emoji": "💧",
              "meaning": "Cooking in clear kelp broth washes away fat and impurities, leaving only the pure essence of the meat.",
              "sourceID": "src_washoku_guide"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "common",
          "orderingTip": "You usually get two dipping sauces: Ponzu (citrus-soy, tart) and Goma-dare (sesame, creamy).",
          "flavorTwist": "Use Ponzu for vegetables and lighter meats, and the rich Goma sauce for beef or pork.",
          "phrases": [
            {
              "phrase": "Aku-tori wo kudasai",
              "meaning": "Could I have a skimmer (for the foam)?"
            },
            {
              "phrase": "Goma-dare no okawari",
              "meaning": "More sesame sauce, please"
            }
          ],
          "nextTimeTip": "Look for restaurants offering 'Kurobuta' (Berkshire pork) shabu-shabu—pork is incredibly tender and sweet when cooked this way.",
          "respectfulFallback": "Is this meat cooked enough?"
        }
      }
    },
    {
      "id": "tonkatsu",
      "displayName": "Tonkatsu",
      "pronunciation": "とんかつ (ton-kaht-soo)",
      "emoji": "🥩",
      "cards": {
        "how": {
          "title": "How to Eat Tonkatsu",
          "culturalDisclaimer": "Casual set-meal (teishoku) dining. The rules are very relaxed.",
          "sourceID": "src_meat_history",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Try the first piece with just a pinch of salt if it's available.",
              "why": "Salt brings out the natural sweetness of the high-quality pork fat, whereas thick sauce can mask it."
            },
            {
              "instruction": "Grind the sesame seeds (goma) in the small bowl yourself, then pour the thick sauce into it.",
              "why": "Freshly ground sesame releases aromatic oils. Mixing the sweet, tangy sauce into it creates a deeply flavorful dip."
            },
            {
              "instruction": "Eat the raw shredded cabbage with the tonkatsu.",
              "why": "The crisp cabbage contains Vitamin U, which theoretically helps digestion. It perfectly cuts through the heavy, fried pork."
            }
          ],
          "doNot": "Don't pour the sauce over the entire cutlet if you want to keep it crispy. Dip individual pieces into the sauce bowl instead."
        },
        "story": {
          "title": "The Story Behind Tonkatsu",
          "body": "Tonkatsu is the ultimate 'Yoshoku' (Western-influenced Japanese food). In the late 19th century, a Tokyo restaurant served a French breaded veal cutlet ('côtelette'). Over time, chefs swapped veal for cheaper pork, used light and airy panko breadcrumbs instead of fine European crumbs, and deep-fried it like tempura rather than pan-frying it. Finally, they pre-sliced it so it could be eaten with chopsticks instead of a knife and fork. It is a masterpiece of cultural adaptation.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Victory",
              "emoji": "🏆",
              "meaning": "Because 'katsu' means 'to win' in Japanese, tonkatsu is traditionally eaten by students before exams or athletes before big games.",
              "sourceID": "src_meat_history"
            },
            {
              "keyword": "Adaptation",
              "emoji": "🧩",
              "meaning": "It shows how Japan internalizes foreign ideas, meticulously improving the texture and eating experience to suit local habits.",
              "sourceID": "src_japanese_cuisine"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "varies",
          "orderingTip": "You must choose between 'Rosu' (loin, fatter and juicier) and 'Hire' (filet, leaner and very tender).",
          "flavorTwist": "Add a tiny dab of yellow mustard (karashi) to the side of the cutlet before dipping. It adds a sharp, sinus-clearing kick.",
          "phrases": [
            {
              "phrase": "Kyabetsu no okawari kudasai",
              "meaning": "More cabbage, please (often free refills!)"
            },
            {
              "phrase": "Rosu-katsu teishoku",
              "meaning": "Pork loin set meal"
            }
          ],
          "nextTimeTip": "Try 'Katsudon' at a casual shop—it's tonkatsu simmered with onions and egg, served over a bowl of rice.",
          "respectfulFallback": "Do you recommend Rosu or Hire today?"
        }
      }
    },
    {
      "id": "unagi",
      "displayName": "Unagi",
      "pronunciation": "うなぎ (oo-nah-gee)",
      "emoji": "🍱",
      "cards": {
        "how": {
          "title": "How to Eat Unagi",
          "culturalDisclaimer": "Unagi preparation (Kanto vs. Kansai style) differs greatly, but the way you eat it is the same.",
          "sourceID": "src_washoku_guide",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Sprinkle a little bit of Sansho (Japanese pepper) over the eel.",
              "why": "The citrusy, numbing spice of sansho cuts the richness of the eel fat and masks any muddy aroma."
            },
            {
              "instruction": "Eat the eel and the rice together in one bite.",
              "why": "The sweet, savory soy glaze (tare) soaks into the rice, creating a unified flavor that is better than the eel alone."
            },
            {
              "instruction": "If served as 'Hitsumabushi', divide it into four portions.",
              "why": "Eat the first part plain, the second with condiments (wasabi/green onions), the third by pouring tea/broth over it, and the last part your favorite way."
            }
          ],
          "doNot": "Don't use too much sansho pepper! It has a very strong numbing effect (similar to Sichuan peppercorns) and can overpower the delicate eel."
        },
        "story": {
          "title": "The Story Behind Unagi",
          "body": "Eel has been eaten in Japan for thousands of years, but the modern 'kabayaki' style (skewered, broiled, glazed) perfected during the Edo period. Interestingly, there's a historic split: in Tokyo (Kanto), the eel is slit down the back, steamed, then grilled, making it incredibly tender. In Osaka (Kansai), it is slit down the belly and grilled directly, resulting in a crispier texture. The Tokyo back-slit originated because Edo was a samurai capital, and slitting the belly resembled 'seppuku' (ritual suicide), which was considered bad luck.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Stamina",
              "emoji": "💪",
              "meaning": "Unagi is famously eaten during the hottest days of summer (Doyo no Ushi no Hi) because it is believed to provide stamina to beat the heat.",
              "sourceID": "src_washoku_guide"
            },
            {
              "keyword": "Patience",
              "emoji": "⏳",
              "meaning": "An old chef saying goes: '3 years to learn skewering, 8 years for slitting, a lifetime for grilling.' Unagi demands extreme mastery.",
              "sourceID": "src_japanese_cuisine"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "varies",
          "orderingTip": "Restaurants usually serve 'Unadon' (in a round bowl) or 'Unaju' (in a lacquered rectangular box). Unaju is generally more premium with more eel.",
          "flavorTwist": "Try 'Shirayaki' (grilled without the sweet sauce, just salt) if you want to taste the pure, unadulterated flavor of the eel. Dip it in soy sauce and wasabi.",
          "phrases": [
            {
              "phrase": "Unaju wo hitotsu",
              "meaning": "One unaju (eel box), please"
            },
            {
              "phrase": "Kimo-sui tsuki de",
              "meaning": "With eel liver soup, please"
            }
          ],
          "nextTimeTip": "Look for a specialty shop serving Nagoya-style 'Hitsumabushi' for a fun, interactive three-step eating experience.",
          "respectfulFallback": "Should I add the sansho pepper before eating?"
        }
      }
    },
    {
      "id": "yakitori",
      "displayName": "Yakitori",
      "pronunciation": "やきとり (yah-kee-toh-ree)",
      "emoji": "🍢",
      "cards": {
        "how": {
          "title": "How to Eat Yakitori",
          "culturalDisclaimer": "Yakitori is deeply casual. These are tips to enjoy it at its absolute best.",
          "sourceID": "src_yakitori_culture",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Bite the meat directly off the skewer.",
              "why": "Using chopsticks to pull the meat off the skewer cooling it down and letting the delicious juices escape. The chef grilled it on the stick for a reason!"
            },
            {
              "instruction": "Eat it immediately while it's hot.",
              "why": "Chicken fat solidifies quickly. Yakitori is best eaten within seconds of leaving the charcoal grill."
            },
            {
              "instruction": "Place your empty bamboo skewers in the wooden cup provided on the table.",
              "why": "The cup (kushi-ire) keeps the table clean and helps the staff safely clear plates and count your order."
            }
          ],
          "doNot": "Don't dunk the skewer into the communal sauce jar if you've already taken a bite! Most shops brush the sauce on for you anyway."
        },
        "story": {
          "title": "The Story Behind Yakitori",
          "body": "While eating fowl is ancient in Japan, modern yakitori stalls flourished after WWII as a cheap, protein-dense street food for working-class citizens. The genius of yakitori is its nose-to-tail philosophy (Mottainai). Everything is used, creating totally different textures and flavors: 'Momo' (juicy thigh), 'Kawa' (crispy skin), 'Tsukune' (meatballs), 'Sunagimo' (crunchy gizzard), and 'Hatsu' (iron-rich heart). It elevated peasant food to a culinary art solely through butchery skills and the mastery of Binchotan (smokeless white charcoal).",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Mottainai",
              "emoji": "♻️",
              "meaning": "Yakitori exemplifies the Japanese belief of 'what a waste', respecting the animal by utilizing every single part of the chicken deliciously.",
              "sourceID": "src_yakitori_culture"
            },
            {
              "keyword": "Relaxation",
              "emoji": "🍻",
              "meaning": "The smoke of a yakitori shop signals the end of the workday. It is the quintessential food of 'salarymen' unwinding over a beer.",
              "sourceID": "src_yakitori_culture"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "common",
          "orderingTip": "You must choose between 'Shio' (salt, highlights the meat) and 'Tare' (sweet soy glaze, rich and caramelized). Generally, order innards with Tare, and wings/breast with Shio.",
          "flavorTwist": "Sprinkle 'Shichimi' (seven-spice blend) over your skewers for a sharp, citrusy heat.",
          "phrases": [
            {
              "phrase": "Omakase de jyu-ppon",
              "meaning": "10 skewers, chef's choice"
            },
            {
              "phrase": "Kore wa shio de, kore wa tare de",
              "meaning": "This one with salt, this one with sauce"
            }
          ],
          "nextTimeTip": "Try an innard cut like 'Hatsu' (heart). It's surprisingly mild, tender, and intensely flavorful.",
          "respectfulFallback": "Do you recommend this with salt (shio) or sauce (tare)?"
        }
      }
    },
    {
      "id": "udon",
      "displayName": "Udon",
      "pronunciation": "うどん (oo-dohn)",
      "emoji": "🍜",
      "cards": {
        "how": {
          "title": "How to Eat Udon",
          "culturalDisclaimer": "Casual dining. Slurping is heavily encouraged in Japan.",
          "sourceID": "src_japanese_cuisine",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "Slurp the thick noodles with gusto.",
              "why": "Slurping brings air into the mouth, which enhances the aroma of the subtle dashi (kelp and bonito broth) and cools the hot noodles."
            },
            {
              "instruction": "Bite through the noodles while slurping if they are too long.",
              "why": "Udon can be very thick and heavy. It's perfectly fine to bite them off rather than trying to inhale the entire strand at once."
            },
            {
              "instruction": "Appreciate the 'Koshi' (texture) as you chew.",
              "why": "Good udon shouldn't just be soft; it should have a firm, bouncy, slightly chewy resistance called 'koshi', which acts as the mark of a master noodle maker."
            }
          ],
          "doNot": "Don't let the noodles sit in the hot soup for too long. They absorb water quickly, meaning they will swell up and lose their vital chewy texture."
        },
        "story": {
          "title": "The Story Behind Udon",
          "body": "Udon is the thickest of Japan's noodles, made simply from wheat flour, water, and salt. While ramen and soba often focus on complex broths or pure grain aromas, udon is obsessed with texture. The kneading process is physically demanding; in Sanuki (Kagawa Prefecture), the undisputed capital of udon, noodle makers traditionally step on the dough with their feet (covered in plastic) to develop the extreme gluten networks required for the perfect bouncy 'koshi'. It is the ultimate fast, cheap, and deeply comforting soul food.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Soul Food",
              "emoji": "🌾",
              "meaning": "In Kagawa, udon isn't just lunch—it's breakfast and a way of life, representing regional pride and the power of simple ingredients.",
              "sourceID": "src_japanese_cuisine"
            },
            {
              "keyword": "Longevity",
              "emoji": "〰️",
              "meaning": "Like all long noodles in Japan, the continuous strands of udon represent a wish for a long and continuous life.",
              "sourceID": "src_washoku_guide"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "common",
          "orderingTip": "At self-service udon shops, grab a tray, order your base udon (hot/cold), slide down the line to add tempura toppings, and pay at the end.",
          "flavorTwist": "Try 'Kama-tama' udon—noodles pulled straight from the boiling pot, mixed immediately with a raw egg and soy sauce. It's like Japanese carbonara.",
          "phrases": [
            {
              "phrase": "Bukkake udon, tsumetai no de",
              "meaning": "Cold udon with concentrated broth poured over, please"
            },
            {
              "phrase": "Negi wo oo-me de",
              "meaning": "Extra green onions, please"
            }
          ],
          "nextTimeTip": "Look for a Sanuki Udon specialized shop and try the noodles cold ('Zaru' or 'Bukkake') to feel the strongest, chewiest texture.",
          "respectfulFallback": "Is this dish served hot or cold?"
        }
      }
    },
    {
      "id": "wagashi",
      "displayName": "Wagashi",
      "pronunciation": "わがし (wah-gah-shee)",
      "emoji": "🍡",
      "cards": {
        "how": {
          "title": "How to Eat Wagashi",
          "culturalDisclaimer": "Usually served alongside tea in formal settings, though casual sweets can be eaten anytime.",
          "sourceID": "src_wagashi_art",
          "confidenceBadge": "common",
          "steps": [
            {
              "instruction": "If served with a kuromoji (wooden pick), use it to cut the sweet into 3 or 4 bite-sized pieces.",
              "why": "Biting directly into a delicate, artistic sweet (namagashi) is considered messy. Cutting it allows you to see the beautiful inner bean paste layers."
            },
            {
              "instruction": "Eat the sweet before taking a sip of the bitter matcha tea.",
              "why": "Wagashi have very low fat content; their purpose is to leave a lingering, elegant sweetness on your tongue that perfectly balances the astringency of the tea."
            },
            {
              "instruction": "Take a moment to look at the sweet and appreciate its shape and color.",
              "why": "Wagashi are edible poems. They are crafted to evoke a specific season, flower, or landscape. Eating them without looking defeats the purpose."
            }
          ],
          "doNot": "Don't expect the rich, buttery sweetness of Western desserts. Wagashi rely almost entirely on plant-based ingredients like azuki beans and rice, representing subtle, delicate flavors."
        },
        "story": {
          "title": "The Story Behind Wagashi",
          "body": "Wagashi translates simply to 'Japanese sweets.' Before sugar became widely available in the 16th century, wagashi were made from fruits and nuts. As the tea ceremony evolved in Kyoto, so did the sweets served with it. Master confectioners developed 'Namagashi' (raw sweets) that act as seasonal markers. Because Japan recognizes not just 4, but 72 micro-seasons, a wagashi shop's lineup changes constantly. A pink cherry blossom sweet appears slightly before spring, acting as a herald of the season to come.",
          "confidenceBadge": "common",
          "symbolisms": [
            {
              "keyword": "Seasons",
              "emoji": "🌸",
              "meaning": "Wagashi are designed to reflect nature's fleeting moments—a frosty leaf in winter or a blooming plum in early spring.",
              "sourceID": "src_wagashi_art"
            },
            {
              "keyword": "Five Senses",
              "emoji": "🧠",
              "meaning": "They appeal to sight (shape), taste, touch (texture), smell, and hearing (the poetic name given to the sweet by the chef).",
              "sourceID": "src_wagashi_art"
            }
          ]
        },
        "tip": {
          "title": "Tips for Your Visit",
          "confidenceBadge": "varies",
          "orderingTip": "Wagashi shops often have a showcase. Just point to the most beautiful one! Ask for 'Namagashi' for the soft, artistic style.",
          "flavorTwist": "Don't just eat the sweets—always pair them with green tea. They are literally half of a complementary pair, designed to be enjoyed together.",
          "phrases": [
            {
              "phrase": "Kore wa nan no hana desu ka",
              "meaning": "What flower does this represent?"
            },
            {
              "phrase": "Matcha to setto de kudasai",
              "meaning": "With a matcha tea set, please"
            }
          ],
          "nextTimeTip": "Try sitting at a traditional tea house in a Japanese garden to eat Wagashi while looking at the scenery it is imitating.",
          "respectfulFallback": "Which sweet is the most seasonal right now?"
        }
      }
    }
]

data['categories'].extend(new_categories)

with open("WashokuData.json", "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)


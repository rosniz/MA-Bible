"""
Catalogue des catégories de combat.

Chaque catégorie a un libellé FR/EN, une consigne pour l'IA et quelques
versets d'ancrage (ordre canonique du livre, chapitre, verset début, fin).
Ces versets servent d'inspiration au modèle et de secours s'il est indisponible.
"""

CATEGORIES = {
    'altars': {
        'fr': 'Briser les autels', 'en': 'Tearing down altars',
        'icon': 'altar',
        'focus': "renverser les autels et alliances contraires à Dieu (idoles, pactes, "
                 "consécrations passées) et les remplacer par l'autel du Seigneur",
        'verses': [(7, 6, 25, 26), (47, 10, 4, 5), (51, 2, 14, 15), (66, 12, 11, 11)],
    },
    'blockages': {
        'fr': 'Lever les blocages', 'en': 'Breaking through blockages',
        'icon': 'gate',
        'focus': "voir s'ouvrir les portes fermées (travail, études, mariage, projets) "
                 "et sortir des stagnations répétées",
        'verses': [(23, 43, 19, 19), (33, 2, 13, 13), (23, 45, 2, 3), (66, 3, 8, 8)],
    },
    'generational': {
        'fr': 'Briser les liens familiaux', 'en': 'Breaking generational bonds',
        'icon': 'tree',
        'focus': "rompre les schémas répétés dans la lignée (esprits familiaux, maladies, "
                 "échecs, divorces récurrents) par l'œuvre de la croix, sans accuser "
                 "ni craindre les membres de la famille",
        'verses': [(48, 3, 13, 14), (26, 18, 20, 20), (47, 5, 17, 17), (19, 107, 14, 14)],
    },
    'deliverance': {
        'fr': 'Délivrance', 'en': 'Deliverance',
        'icon': 'chain',
        'focus': "être libéré de l'oppression, de la peur et des attaques spirituelles, "
                 "et marcher dans la liberté acquise par Christ",
        'verses': [(42, 4, 18, 19), (43, 8, 36, 36), (19, 91, 1, 4), (59, 4, 7, 7)],
    },
    'healing': {
        'fr': 'Guérison', 'en': 'Healing',
        'icon': 'heart',
        'focus': "demander la guérison du corps, de l'âme ou des émotions, avec foi et en "
                 "continuant les soins médicaux",
        'verses': [(23, 53, 4, 5), (24, 30, 17, 17), (59, 5, 14, 16), (2, 15, 26, 26)],
    },
    'provision': {
        'fr': 'Provision et finances', 'en': 'Provision and finances',
        'icon': 'wheat',
        'focus': "sortir de la dette et du manque, recevoir la provision de Dieu et "
                 "gérer avec sagesse et générosité",
        'verses': [(50, 4, 19, 19), (5, 8, 18, 18), (39, 3, 10, 10), (19, 23, 1, 1)],
    },
    'family': {
        'fr': 'Foyer et famille', 'en': 'Home and family',
        'icon': 'home',
        'focus': "restaurer la paix et l'unité du foyer, le couple, les enfants et le "
                 "salut des proches",
        'verses': [(6, 24, 15, 15), (44, 16, 31, 31), (19, 127, 1, 1), (51, 3, 13, 14)],
    },
    'addiction': {
        'fr': 'Liberté face aux dépendances', 'en': 'Freedom from addiction',
        'icon': 'unlock',
        'focus': "être libéré d'une dépendance (alcool, pornographie, écrans, tabac...) "
                 "jour après jour, avec l'aide de Dieu et d'un accompagnement",
        'verses': [(46, 10, 13, 13), (45, 6, 14, 14), (48, 5, 1, 1), (55, 1, 7, 7)],
    },
    'direction': {
        'fr': 'Direction et appel', 'en': 'Guidance and calling',
        'icon': 'compass',
        'focus': "discerner la volonté de Dieu pour une décision, une vocation ou un "
                 "appel au ministère",
        'verses': [(20, 3, 5, 6), (19, 32, 8, 8), (23, 30, 21, 21), (24, 29, 11, 11)],
    },
    'other': {
        'fr': 'Autre combat', 'en': 'Another battle',
        'icon': 'shield',
        'focus': "le combat personnel décrit par l'utilisateur",
        'verses': [(49, 6, 10, 11), (45, 8, 37, 37), (6, 1, 9, 9), (50, 4, 13, 13)],
    },
}

CATEGORY_CHOICES = [(key, value['fr']) for key, value in CATEGORIES.items()]

# Jéricho : le verset de la muraille qui tombe, pour le dernier jour.
JERICHO_VERSE = (6, 6, 20, 20)

PROFILE_GUIDANCE = {
    'child': "un enfant de 6 à 12 ans : phrases très courtes, mots simples, ton doux et "
             "rassurant, aucune image effrayante ni vocabulaire de démons ; Jésus est "
             "plus fort que tout. Prière au « je », simple.",
    'youth': "un jeune de 13 à 25 ans : ton direct et vivant, exemples concrets "
             "(études, amis, réseaux sociaux), sans jargon religieux.",
    'adult': "un adulte : ton chaleureux et profond, applications concrètes au "
             "quotidien (travail, foyer, responsabilités).",
    'family': "une famille qui prie ensemble : prière au « nous », compréhensible par "
              "les enfants présents, avec un moment où chacun peut parler.",
    'ministry': "un serviteur de Dieu (pasteur, prêtre, prophète, responsable) : "
                "profondeur théologique, intercession pour ceux dont il a la charge, "
                "vigilance sur l'humilité et le repos.",
}

DAY_PHASES = [
    (0.25, "fondation : repentance, se placer sous l'autorité de Christ, poser la "
           "Parole comme fondement"),
    (0.75, "combat : proclamer la Parole, résister, persévérer malgré l'attente"),
    (1.01, "victoire : foi dans l'accomplissement, louange anticipée, gratitude "
           "(comme le septième jour autour de Jéricho)"),
]


def category_label(key: str, language: str = 'fr') -> str:
    cat = CATEGORIES.get(key, CATEGORIES['other'])
    return cat.get(language, cat['fr'])


def day_phase(day_number: int, duration: int) -> str:
    ratio = day_number / duration
    for limit, label in DAY_PHASES:
        if ratio <= limit:
            return label
    return DAY_PHASES[-1][1]

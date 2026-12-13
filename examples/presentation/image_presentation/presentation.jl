#%% md id=titre title bg=midnight layout=title
# EPIDEMIC LAB

**Concevoir une application interactive de simulation multi-agents**

Julia · Agents.jl · Bonito · WGLMakie

#%% md id=n_titre notes
Bonjour. Je présente d'abord les principes généraux d'une application de simulation interactive, puis je montre comment Epidemic Lab les met en oeuvre.

#%% md id=sommaire bg=nebula
## Plan

::: incremental
1. **Simuler** : le principe d'un modèle à base d'agents
2. **Architecturer** : séparer le calcul de l'affichage
3. **Interagir** : entrées, états d'exécution, programmation réactive
4. **Application** : Epidemic Lab, du général au concret
5. **Cas d'étude** : une exécution analysée
6. **Bilan** : limites et perspectives
:::

#%% md id=p_simuler bg=ocean layout=section
# 1. Simuler

Le principe d'un modèle à base d'agents

#%% md id=besoin bg=midnight
## Pourquoi un modèle exécutable ?

Certains systèmes ne peuvent pas être étudiés par l'expérience directe : épidémies, trafic, marchés, écosystèmes. On construit alors un **modèle exécutable** :

- une **représentation simplifiée** du système
- un **ensemble de règles** explicites
- des **mesures** pour observer son évolution

!!! note "Simulation et prévision"
    Une simulation explore les conséquences de **règles et de paramètres donnés**. Elle ne prédit pas la réalité : la qualité du résultat dépend de celle du modèle.

#%% md id=deux_approches bg=midnight
## Deux familles de modèles

| | Modèle compartimental | Modèle à base d'agents |
|---|---|---|
| **Entité modélisée** | des groupes (effectifs) | chaque individu |
| **Représentation** | équations différentielles | objets et règles locales |
| **Approche** | descendante | ascendante |
| **Hétérogénéité** | difficile | naturelle (position, état) |
| **Espace** | souvent ignoré | explicite (grille, graphe) |
| **Coût de calcul** | faible | croît avec le nombre d'agents |

Epidemic Lab utilise l'approche **à base d'agents** : les statistiques globales ne sont pas posées, elles **émergent** des comportements individuels.

#%% md id=anatomie_abm bg=midnight
## Anatomie d'un modèle à base d'agents

Tout modèle à base d'agents se décompose en cinq éléments :

| Élément | Rôle | Dans Epidemic Lab |
|---|---|---|
| **Agents** | entités autonomes avec un état interne | une personne, avec son état de santé |
| **Environnement** | espace où ils évoluent | une grille |
| **Règles** | transitions d'état à chaque pas | les passages S, E, I, R |
| **Ordonnancement** | ordre et rythme des mises à jour | un pas = un jour |
| **Aléa** | choix probabilistes | contagion, guérison |

L'aléa est piloté par un **générateur pseudo-aléatoire** : fixer sa graine rend une exécution **reproductible**.

#%% md id=boucle bg=midnight
## La boucle de simulation

Le coeur de tout simulateur est une boucle sur le temps discret :

```julia
model = initialiser(parametres)          # état initial

for t in 1:duree
    for agent in agents(model)           # chaque agent applique ses règles
        agent_step!(agent, model)
    end
    mesurer!(model, t)                   # comptages, indicateurs
end
```

Trois propriétés à retenir :

- **déterministe en structure** (même boucle à chaque exécution)
- **stochastique en contenu** (les tirages aléatoires changent le résultat)
- **état complet dans `model`** : on peut donc la **suspendre** et la **reprendre**

#%% md id=seirs bg=midnight
## Exemple : l'automate SEIRS

![Cycle SEIRS](images_presentation/schema_seirs.png){width=100%}

Les règles d'un agent forment un **automate fini** à quatre états :

| État | Signification | Sortie de l'état |
|---|---|---|
| **S** Sain | sensible à l'infection | contact avec un infecté, selon la contagiosité |
| **E** Exposé | incubation, non contagieux | après la durée de latence |
| **I** Infecté | contagieux | après la durée d'infection : guérison ou décès |
| **R** Rétabli | immunisé | après la durée d'immunité, retour en S |

Le retour R vers S distingue SEIRS de SEIR : l'immunité est **temporaire**.

#%% md id=p_archi bg=ocean layout=section
# 2. Architecturer

Séparer le calcul de l'affichage

#%% md id=mvc bg=midnight
## Le principe de séparation des responsabilités

Une application interactive mélange trois préoccupations. Les séparer est la règle de base, formalisée par le patron **Modèle, Vue, Contrôleur** :

| Couche | Responsabilité | Ne doit pas connaître |
|---|---|---|
| **Modèle** | état et règles de la simulation | l'affichage |
| **Contrôleur** | pilote l'exécution, relie entrées et modèle | le détail du rendu |
| **Vue** | affiche l'état, recueille les actions | les règles du modèle |

Bénéfices : **tester** le modèle sans interface, **changer** l'affichage sans toucher aux règles, **répartir** le travail.

#%% md id=client_serveur bg=midnight
## Application web locale : client et serveur

```
Navigateur (client)  <──── HTTP / WebSocket ────>  Julia (serveur)
  affiche, capte les clics                          calcule, tient l'état
```

- Le **calcul reste côté serveur**, en Julia
- Le navigateur n'est qu'un **terminal d'affichage**
- Une **WebSocket** garde un canal ouvert : le serveur peut **pousser** des mises à jour sans que le client les demande

Epidemic Lab est servi en local, à l'adresse `127.0.0.1:8080`.

#%% md id=p_interagir bg=ocean layout=section
# 3. Interagir

Entrées, états d'exécution, programmation réactive

#%% md id=entrees bg=midnight
## Les entrées : des paramètres typés et bornés

Une interface de simulation est d'abord un **formulaire de paramètres**. Chaque widget impose un **type** et une **plage de valeurs**, ce qui évite les entrées invalides par construction.

| Widget | Type de donnée | Exemple |
|---|---|---|
| Curseur entier | entier borné | effectif d'une population |
| Curseur réel | flottant dans [0, 1] | une probabilité |
| Liste de choix | énumération | une stratégie |
| Bouton | événement | lancer, suspendre |

Principe : **valider à la source**. Un modèle qui reçoit un paramètre déjà valide n'a pas à gérer d'erreur de saisie.

#%% md id=etats_exec bg=midnight
## Les états d'exécution : une machine à états

Une simulation interactive a elle-même un **cycle de vie**. On le modélise par un automate :

```
            LANCER                 PAUSE
inactif ───────────▶ en cours ───────────▶ en pause
                      │  ▲                    │
                      │  └────── PAUSE ───────┘   (reprise)
                      ▼
                   terminé    (t = durée)
```

Règles de conception :

- chaque **bouton** déclenche une **transition**, pas une action isolée
- une transition **interdite** désactive le bouton correspondant
- l'état du modèle est **conservé** pendant la pause

#%% md id=non_bloquant bg=midnight
## Ne pas bloquer l'interface

Une simulation longue exécutée dans le fil principal **gèle** la page. La solution est de lancer la boucle dans une **tâche asynchrone** :

```julia
@async begin
    while etat[] == :en_cours && t[] < duree
        step!(model)             # un pas de simulation
        publier!(model)          # met à jour les valeurs observées
        sleep(1 / vitesse)       # cadence réglable
    end
end
```

Le paramètre de **vitesse** n'agit pas sur le calcul, mais sur la **pause entre deux pas** : il règle la cadence d'affichage.

#%% md id=reactif bg=midnight
## La programmation réactive

Question centrale : **comment l'affichage reste-t-il à jour ?**

- **Approche impérative** : on écrit à la main « quand X change, redessine Y ». Source d'oublis et d'incohérences.
- **Approche réactive** : on déclare **de quoi dépend** chaque élément, et le système propage les changements.

Le mécanisme est celui des **observables** (patron Observateur) :

```
   Observable  ──── notifie ───▶  abonnés (vues, valeurs dérivées)
  (valeur surveillée)             recalcul automatique
```

Modifier une observable déclenche le recalcul de **tout ce qui en dépend**, et seulement cela.

#%% md id=graphe bg=midnight
## Un graphe de dépendances

Les observables forment un **graphe orienté acyclique** :

```
widgets ──▶ model ──▶ effectifs[S,E,I,R] ──▶ compteurs
                  ├──▶ effectifs (historique) ──▶ courbes
                  ├──▶ positions + états ──────▶ grille
                  └──▶ événements ─────────────▶ journal
```

Conséquences :

- **une seule source de vérité** : toutes les vues lisent les mêmes données
- les vues **ne peuvent pas se contredire**
- ajouter une vue = ajouter **un abonné**, sans modifier le reste

#%% md id=derive bg=midnight
## Valeurs dérivées : `map`

```julia
progression = map(sim.progression, sim.alerte_prog) do p, alerte
    couleur = alerte ? "linear-gradient(90deg,#f43f5e,#fb923c)" :
                       "linear-gradient(90deg,#7c5cff,#38bdf8)"
    barre(p, couleur; style="margin-bottom:18px")
end
```

`map` crée une **observable dérivée** : sa valeur est une **fonction pure** de deux observables, l'avancement et l'alerte. Quand l'une change, la barre est reconstruite : violet et bleu normalement, rouge et orange en alerte.

On décrit **ce dont l'affichage dépend**, pas **quand** le mettre à jour.

#%% md id=rendu bg=midnight
## Le rendu graphique

Trois types de sorties, chacune adaptée à une structure de données :

| Sortie | Structure de données | Question à laquelle elle répond |
|---|---|---|
| **Compteurs** | vecteur de 4 entiers | combien, maintenant ? |
| **Courbes** | séries temporelles | comment cela évolue ? |
| **Grille** | collection d'agents positionnés | où ? |
| **Journal** | flux d'événements | que s'est-il passé ? |

Le tracé est assuré par **WGLMakie**, qui dessine en **WebGL** dans le navigateur : les graphiques restent fluides même mis à jour à chaque pas.

#%% md id=p_appli bg=ocean layout=section
# 4. Application

Epidemic Lab, du général au concret

#%% md id=correspondance bg=midnight
## Des principes à leur réalisation

| Principe général | Réalisation dans Epidemic Lab |
|---|---|
| Modèle à base d'agents | Agents.jl : agents, grille, règles SEIRS |
| Aléa reproductible | module Random |
| Séparation en couches | un fichier par responsabilité |
| Serveur et client | Bonito, sur `127.0.0.1:8080` |
| Widgets typés et bornés | curseurs, liste, boutons |
| Observables | valeurs surveillées qui alimentent les vues |
| Rendu WebGL | WGLMakie : grille et courbes |
| Apparence | feuille `style.css` |

#%% md id=fichiers bg=midnight
## Organisation du projet

![Fichiers](images_presentation/schema_fichiers.png){width=74%}

Un fichier par responsabilité : modèle, simulation, graphiques, page web, style.

#%% md id=vue bg=nebula
## Anatomie de la page

:::: columns
::: {.column width="50%"}
![Page numérotée](images_presentation/page_complete.png){height=520}
:::
::: column
**Entrées** (à gauche)

1. Panneau de paramètres
2. Commandes d'exécution

**Sorties** (à droite)

3. Ligne d'état
4. Compteurs par état
5. Indicateurs agrégés
6. Progression
7. Grille spatiale
8. Journal d'événements
9. Courbes temporelles
:::
::::

#%% md id=params bg=midnight
## Les paramètres du modèle

| Paramètre | Rôle dans le modèle | Plage |
|---|---|---|
| Population | nombre d'agents | 10 à 300 |
| Infectés initiaux | agents en état I au pas 0 | 0 à 50 |
| Contagiosité | probabilité de transmission | 0 à 1 |
| Latence | durée de l'état E (jours) | |
| Durée infection | durée de l'état I (jours) | |
| Guérison | probabilité de guérir en fin d'infection | 0 à 1 |
| Immunité | durée de l'état R (jours) | |
| Masques | réduction de la transmission | 0 à 1 |
| Vaccination | protection des agents sains | 0 à 1 |
| Stratégie | Classique ou Protégée | liste |
| Vitesse | cadence de l'animation | 1 à 10 |
| Durée | horizon de simulation (jours) | 20 à 200 |

#%% md id=commandes bg=midnight
## Les commandes

![Boutons](images_presentation/schema_boutons.png){width=70%}

- **LANCER** : construit un **nouveau modèle** à partir des valeurs courantes des widgets, puis démarre la boucle
- **PAUSE** : suspend la boucle **sans perdre l'état** ; un second appui reprend au même jour

C'est la machine à états vue plus haut, avec deux boutons pour quatre états.

#%% md id=flux bg=midnight
## Du clic à l'affichage

![Trajet des données](images_presentation/schema_flux.png){width=100%}

Un clic sur LANCER lit les widgets, crée le modèle, démarre la tâche asynchrone. À chaque pas, les observables sont mises à jour, et les compteurs, courbes, grille et journal se **redessinent automatiquement**, sans rechargement de page.

#%% md id=p_cas bg=aurora layout=section
# 5. Cas d'étude

Une exécution : 80 agents, 45 infectés, 50 jours

#%% md id=cas_config bg=midnight
## Configuration de l'exécution

Pour illustrer, on choisit un scénario volontairement sévère :

- **80** agents dont **45** infectés au pas 0 (56 % de la population)
- contagiosité **0,65**, latence **8** jours, infection **25** jours
- guérison **0,6**, immunité **40** jours
- masques **0,5**, vaccination **0,6**, horizon de **50** jours

Un départ avec plus de la moitié de malades permet d'observer une épidémie **déjà installée**.

#%% md id=statut_etats bg=midnight
## État final et indicateurs

![États](images_presentation/etats.png){width=90%}

À t = 50 : **68** sains, **3** exposés, **15** infectés, **24** guéris, **59** décès cumulés.

![Indicateurs](images_presentation/indicateurs.png){width=90%}

**Pic** : 62 infectés au jour 24. Il reste 18 porteurs : l'épidémie n'est **pas éteinte** à l'horizon choisi.

#%% md id=grille bg=midnight
## Vue spatiale et journal

:::: columns
::: {.column width="48%"}
![Grille](images_presentation/grille.png){height=440}
:::
::: column
La **grille** donne ce que les compteurs ne donnent pas : la **structure spatiale**, avec des foyers de rouge (I) et de vert (R) et des cases vides.

Le **journal** est un flux d'événements, le plus récent en premier : initialisation, **alerte** (seuil de 30 % franchi, ici 56 %), premier décès.
:::
::::

#%% md id=courbes bg=midnight
## Dynamique temporelle

![Courbes](images_presentation/courbes.png){width=82%}

Axe horizontal : jours. Axe vertical : effectifs. L'étoile marque le pic d'infection.

#%% md id=phase1 bg=midnight
## Lecture des courbes : le rôle des délais

**Jours 0 à 8, incubation.** Les infectés restent stables (environ 43) alors que les exposés augmentent vite.

::: step
La **latence** retarde la visibilité de la propagation.
:::

**Jours 8 à 24, croissance.** Les exposés passent en I, et la courbe monte jusqu'au maximum de 62. Aucune guérison n'est possible avant 25 jours.

::: step
C'est la fenêtre où une mesure de protection aurait le plus d'effet.
:::

#%% md id=phase3 bg=midnight
## Lecture des courbes : une discontinuité

**Jour 25.** Les infectés chutent de 62 à environ 28, les guéris passent de 0 à 20.

::: step
Cause : les agents infectés au départ ont **la même échéance** (25 jours) et sortent de l'état I **ensemble**. Environ 20 guérisons pour 34 sorties, proche du paramètre 0,6.
:::

**Jours 26 à 50.** Un rebond jusqu'à 35 vers le jour 32 (agents contaminés plus tard), puis une décroissance jusqu'à 15.

::: step
Les durées **déterministes** créent des effets de synchronisation. Ils disparaîtraient avec des durées tirées aléatoirement.
:::

#%% md id=comparaison bg=midnight
## Comparer deux exécutions

| | Exécution A | Exécution B |
|---|---|---|
| Population | 150 | 80 |
| Infectés initiaux | 10 (7 %) | 45 (56 %) |
| Pic d'infection | 29 | 62 |
| Jour du pic | 23 | 24 |
| Décès | 81 | 59 |
| Immunisés finaux | 5 % | 22 % |

A et B diffèrent par **plusieurs paramètres** et par le hasard : on ne peut pas attribuer la différence à un seul. Une bonne expérience fait varier **un paramètre à la fois**, avec **plusieurs répétitions**.

#%% md id=p_bilan bg=ocean layout=section
# 6. Bilan

Limites et perspectives

#%% md id=limites bg=midnight
## Limites identifiées

::: incremental
- **Cohérence du modèle** : vivants et décès cumulés dépassent la population initiale. L'invariant « conservation de la population » n'est pas respecté et doit être vérifié dans les règles de transition.
- **Journal** : il annonce un pic passé au jour 1 alors que le pic est au jour 24. La condition de détection est à corriger.
- **Grille** : légèrement coupée en haut et à droite (limites d'axes).
- **Courbes** : légende peu lisible sur fond sombre (contraste).
:::

#%% md id=pistes bg=midnight
## Perspectives

**Tests** : vérifier les invariants (conservation de la population, valeurs limites) avant d'ajouter des fonctionnalités.

**Statistiques** : répéter N exécutions avec des graines différentes, et afficher moyenne et dispersion.

**Comparaison** : superposer deux exécutions sur un même graphique.

**Export** : sauvegarder les séries temporelles (CSV) pour une analyse externe.

#%% md id=conclusion bg=nebula
## Conclusion

Une application de simulation interactive repose sur trois idées :

1. un **modèle** exécutable (agents, règles, aléa)
2. une **architecture en couches** qui isole le calcul de l'affichage
3. une **interface réactive** où les vues dérivent d'une source de vérité unique

Epidemic Lab applique ces principes à une épidémie SEIRS. L'exécution étudiée montre en plus le rôle des **délais** : la latence retarde la montée, la durée d'infection provoque la rupture du jour 25.

#%% md id=fin bg=aurora layout=title
# Merci

**Démonstration et questions**

#%% md id=n_fin notes
Démonstration : 80 agents, 45 infectés, lancer, mettre en pause vers le jour 24 pour montrer le pic, puis reprendre.
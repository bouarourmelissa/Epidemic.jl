try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% md id=titre title bg=midnight layout=title
@md"""
# 🦠 EPIDEMIC LAB

**Un laboratoire interactif pour simuler une épidémie**

Modèle SEIRS · Projet Julia
"""

#%% md id=n_titre notes
@md"""
Bonjour. Je présente Epidemic Lab, une interface web en Julia pour simuler la propagation d'une maladie et tester des réglages.
"""

#%% md id=sommaire bg=nebula
@md"""
## 🧭 Au programme

::: incremental
1. **Le contexte** : pourquoi simuler, et avec quel modèle
2. **L'interface** : chaque zone et chaque réglage
3. **Une simulation** analysée résultat par résultat
4. **La technique** : fichiers, outils et code
5. **Le bilan** : limites et améliorations
:::
"""

#%% md id=intro bg=midnight
@md"""
## 🌍 Le contexte

Quand une maladie contagieuse apparaît, on se pose vite des questions : **combien** de personnes seront touchées, **à quel moment** les malades seront les plus nombreux, et **que change** une mesure de protection ?

On ne peut évidemment pas faire ces essais sur de vraies personnes. Epidemic Lab crée donc une **population virtuelle** dans laquelle on fait circuler un virus, puis on observe ce qui se passe.

!!! note "Une simulation n'est pas une prévision"
    Elle montre ce qui arrive **selon les règles et les réglages choisis**.
"""

#%% md id=agents bg=midnight
@md"""
## 👥 Un modèle à base d'agents

Chaque personne de la population est un **agent** : un petit élément indépendant, placé sur une **grille**, qui possède son propre **état de santé**.

Le temps avance **jour par jour**. À chaque jour, l'état d'une personne peut changer : elle peut être touchée par la maladie, devenir contagieuse, guérir ou redevenir vulnérable.

Les chiffres globaux ne sont pas calculés à l'avance : ils viennent de **l'addition de toutes les situations individuelles**. Comme le **hasard** intervient, deux lancements identiques peuvent donner des résultats différents.
"""

#%% md id=modele bg=midnight
@md"""
## 🔁 Le cycle SEIRS

![Cycle SEIRS](images_presentation/schema_seirs.png){width=100%}

Le nom **SEIRS** décrit le parcours d'une personne : **S**ain, **E**xposé, **I**nfecté, **R**établi, puis de nouveau **S**ain. Ce dernier retour signifie que la protection obtenue après la guérison **n'est pas définitive**.
"""

#%% md id=etats_def bg=midnight
@md"""
## 🚦 Les quatre états

🔵 **Sain** : la personne n'est pas malade, mais elle peut être contaminée.

🟠 **Exposé** : elle a attrapé le virus, mais la maladie **incube**. Cette période correspond à la **latence**.

🔴 **Infecté** : elle est malade et peut **transmettre** le virus aux autres. C'est l'état qu'on cherche à limiter.

🟢 **Guéri** : elle est **immunisée** pendant un certain temps, avant de redevenir saine.
"""

#%% md id=p_interface bg=ocean layout=section
@md"""
# L'interface

Chaque zone, chaque réglage
"""

#%% md id=usage bg=midnight
@md"""
## 🎯 Le principe d'utilisation

![Étapes](images_presentation/schema_usage.png){width=100%}

L'utilisateur **règle** la population et le virus, **lance** la simulation, **observe** son évolution, puis **modifie** un réglage pour comparer. C'est cette boucle qui transforme l'application en véritable **laboratoire**.
"""

#%% md id=vue bg=nebula
@md"""
## 🖥️ La page complète

:::: columns
::: {.column width="50%"}
![Page numérotée](images_presentation/page_complete.png){height=520}
:::
::: column
La page est organisée en **deux parties** : les commandes à gauche, les résultats à droite.

1. Réglages
2. Lancer et Pause
3. Ligne d'état
4. États de santé
5. Indicateurs
6. Barre de progression
7. Grille
8. Journal
9. Courbes
:::
::::
"""

#%% md id=entete bg=nebula layout=center
@md"""
## ✨ L'en-tête

![En-tête](images_presentation/titre_appli.png){width=55%}

L'en-tête annonce le nom de l'application, **Epidemic Lab**, et le modèle utilisé, **SEIRS**. Les couleurs violettes et les cartes aux coins arrondis sont définies dans le fichier **style.css**, ce qui donne à toute la page une apparence cohérente.

La page s'ouvre dans un navigateur à l'adresse `127.0.0.1:8080` : elle est servie par **mon propre ordinateur**.
"""

#%% md id=population bg=midnight
@md"""
## 🌍 La population

:::: columns
::: {.column width="36%"}
![Population](images_presentation/population.png){width=92%}
:::
::: column
**Population** (10 à 300) fixe le nombre de personnes au départ.

**Infectés initiaux** (0 à 50) fixe le nombre de personnes déjà malades au **jour 0**.

Dans l'exemple étudié, on a **80 personnes** dont **45 infectées** : plus de la moitié de la population est malade dès le début. C'est un scénario **très sévère**, choisi pour observer une épidémie déjà bien installée.
:::
::::
"""

#%% md id=virus bg=midnight
@md"""
## 🧬 La transmission

:::: columns
::: {.column width="30%"}
![Virus](images_presentation/virus.png){width=90%}
:::
::: column
**Contagiosité** (ici **0,65**) : règle la facilité avec laquelle le virus passe d'une personne à une autre. Plus la valeur est proche de 1, plus la transmission est facile.

**Latence** (ici **8 jours**) : c'est le temps d'incubation. Une personne exposée ne devient infectée qu'après ce délai, ce qui crée un **décalage** entre la contamination et la maladie.
:::
::::
"""

#%% md id=virus2 bg=midnight
@md"""
## ⏳ La maladie et l'immunité

:::: columns
::: {.column width="30%"}
![Virus](images_presentation/virus.png){width=90%}
:::
::: column
**Durée infection** (ici **25 jours**) : le temps pendant lequel une personne reste malade.

**Guérison** (ici **0,6**) : la chance de guérir. Avec cette valeur, on s'attend à environ **6 guérisons sur 10** à la fin de la maladie.

**Immunité** (ici **40 jours**) : la durée de protection après la guérison. Passé ce délai, la personne peut **retomber malade**.
:::
::::
"""

#%% md id=protection bg=midnight
@md"""
## 🛡️ La protection

:::: columns
::: {.column width="32%"}
![Protection](images_presentation/protection.png){width=90%}
:::
::: column
**Masques** (ici **0,5**) : représente le port du masque, qui vise à **freiner la transmission**.

**Vaccination** (ici **0,6**) : représente la part de protection par le vaccin, qui vise à **préserver les personnes saines**.

**Stratégie de transmission** : une liste propose **Classique** ou **Protégée**. On peut ainsi comparer deux manières de transmettre le virus sans toucher aux autres réglages.
:::
::::
"""

#%% md id=rythme bg=midnight
@md"""
## ⏱️ Le rythme

:::: columns
::: {.column width="34%"}
![Rythme](images_presentation/rythme.png){width=92%}
:::
::: column
**Vitesse** (1 à 10) règle la rapidité de l'animation à l'écran. Une vitesse faible permet de commenter chaque étape, une vitesse élevée donne rapidement le résultat.

**Durée (jours)** (20 à 200) fixe la longueur de la période simulée. Ici, **50 jours**. Une durée plus longue permet d'observer le retour à l'état sain, puis d'éventuelles **nouvelles vagues**.
:::
::::
"""

#%% md id=boutons bg=midnight
@md"""
## ▶️ Les deux boutons

:::: columns
::: {.column width="32%"}
![Boutons](images_presentation/boutons.png){width=92%}
:::
::: column
**LANCER** crée une simulation avec les réglages affichés et la fait avancer jour après jour. La page reste utilisable pendant ce temps.

**PAUSE** suspend une simulation **en cours**. Un second clic la fait **reprendre** au même jour. C'est très pratique pour s'arrêter au moment du pic et l'expliquer.
:::
::::

![États des boutons](images_presentation/schema_boutons.png){width=75%}
"""

#%% md id=p_resultats bg=aurora layout=section
@md"""
# Une simulation analysée

80 personnes · 45 infectés · 50 jours
"""

#%% md id=statut_etats bg=midnight
@md"""
## 🔢 La situation finale

![États](images_presentation/etats.png){width=90%}

La **ligne d'état** indique que la simulation est **terminée**, au jour 50 sur 50, avec **59 décès**. Les quatre cartes donnent la répartition des vivants : **68 sains**, **3 exposés**, **15 infectés** et **24 guéris**.

L'épidémie **n'est donc pas finie** : 18 personnes portent encore le virus et peuvent entretenir la transmission.
"""

#%% md id=indicateurs bg=midnight
@md"""
## 🏔️ Les indicateurs

![Indicateurs](images_presentation/indicateurs.png){width=90%}

Le **pic d'infection** atteint **62 personnes** au **jour 24** : c'est le moment le plus critique. Les **59 décès** sont le total cumulé depuis le début.

Les **22 % d'immunisés** représentent la part des vivants actuellement protégés (24 sur 110). En dessous, la **barre de progression** entièrement remplie confirme que les 50 jours sont écoulés.
"""

#%% md id=grille bg=midnight
@md"""
## 🗺️ La grille de la population

:::: columns
::: {.column width="48%"}
![Grille](images_presentation/grille.png){height=440}
:::
::: column
Chaque **point** représente une personne, et sa **couleur** donne son état :

- 🔵 saine
- 🟠 exposée
- 🔴 infectée
- 🟢 guérie

La grille apporte une information que les chiffres ne donnent pas : la **position** des malades. On voit des **groupes** de points rouges et verts, surtout vers le bas, et des **cases vides**.
:::
::::
"""

#%% md id=journal bg=midnight
@md"""
## 📰 Le journal

:::: columns
::: {.column width="40%"}
![Journal](images_presentation/journal.png){width=94%}
:::
::: column
Le journal **raconte** la simulation en phrases. Il se lit **de bas en haut**, car le message le plus récent est placé en premier.

- **Jour 0** : départ avec 45 infectés sur 80 personnes
- **Jour 0** : **alerte**, plus de 30 % d'infectés
- **Jour 1** : annonce d'un pic passé
- **Jour 1** : premier décès

L'alerte se déclenche immédiatement, puisque **56 %** de la population est malade.
:::
::::
"""

#%% md id=courbes bg=midnight
@md"""
## 📈 Les courbes d'évolution

![Courbes](images_presentation/courbes.png){width=82%}

L'axe horizontal représente les **jours**, l'axe vertical le **nombre de personnes**. Chaque état a sa **courbe** et l'**étoile** marque le pic d'infection.
"""

#%% md id=phase1 bg=midnight
@md"""
## 1️⃣ Jours 0 à 8 : l'incubation

L'épidémie démarre avec **45 infectés**. Pendant les premiers jours, la courbe rouge reste presque **stable**, autour de 43.

Dans le même temps, la courbe orange **monte rapidement** : de nouvelles personnes sont contaminées, mais elles sont encore en période d'incubation. La courbe bleue des personnes saines **baisse** au début.

::: step
La maladie se propage donc **avant d'être visible** dans le nombre de malades.
:::
"""

#%% md id=phase2 bg=midnight
@md"""
## 2️⃣ Jours 8 à 24 : la montée

Une fois les **8 jours de latence** écoulés, les personnes exposées deviennent infectées. La courbe rouge **grimpe** : elle dépasse 50 vers le jour 10, puis continue lentement.

Elle atteint son **maximum de 62** au **jour 24**. Aucune guérison n'apparaît encore : la courbe verte reste à **zéro**, car la maladie dure 25 jours.

::: step
C'est la période où les **mesures de protection** seraient les plus utiles.
:::
"""

#%% md id=phase3 bg=midnight
@md"""
## 3️⃣ Jour 25 : le grand tournant

Entre le jour 24 et le jour 25, la courbe rouge **chute brutalement**, de 62 à 28 environ. Au même moment, la courbe verte **saute** de 0 à 20.

L'explication : les personnes malades depuis le début arrivent **ensemble** à la fin des **25 jours** d'infection. Une partie guérit, le reste quitte les infectés.

::: step
Environ 20 guérisons pour 34 sorties : c'est proche du réglage de guérison de **0,6**.
:::
"""

#%% md id=phase4 bg=midnight
@md"""
## 4️⃣ Jours 26 à 50 : le reflux

Après la chute, les infectés **remontent** jusqu'à 35 environ vers le jour 32 : les personnes contaminées plus tard tombent malades à leur tour. C'est un **petit rebond**.

Ensuite, la courbe rouge **descend** jusqu'à 15. Les exposés deviennent rares et les guéris se stabilisent autour de 24.

::: step
L'épidémie **ralentit**, mais elle n'a pas disparu au jour 50.
:::
"""

#%% md id=comparaison bg=midnight
@md"""
## ⚖️ Comparer deux simulations

| | Simulation A | Simulation B |
|---|---|---|
| Population | 150 | 80 |
| Infectés au départ | 10 (7 %) | 45 (56 %) |
| Pic d'infection | 29 | 62 |
| Jour du pic | 23 | 24 |
| Décès | 81 | 59 |
| Immunisés à la fin | 5 % | 22 % |

Avec beaucoup de malades au départ, le **pic** est bien plus haut. Attention : **la population change aussi** entre A et B, et le hasard intervient. Pour isoler l'effet d'un réglage, il faut n'en modifier **qu'un seul** et répéter l'essai.
"""

#%% md id=p_technique bg=ocean layout=section
@md"""
# La technique

Comment l'application est construite
"""

#%% md id=fichiers bg=midnight
@md"""
## ⚙️ L'organisation du projet

![Fichiers](images_presentation/schema_fichiers.png){width=74%}

Le projet est découpé en fichiers qui ont chacun **un rôle** : le modèle, la simulation, les graphiques, la page web et le style. Ce découpage rend le code plus **lisible** et plus facile à **corriger**.
"""

#%% md id=outils bg=midnight
@md"""
## 🧰 Les outils utilisés

| Outil | Rôle dans le projet |
|---|---|
| **Julia** | le langage de programmation |
| **Agents.jl** | le modèle à base d'agents et la grille |
| **Random** | la part de hasard |
| **WGLMakie** | la grille et les courbes dans le navigateur |
| **Bonito** | les curseurs, les boutons, les cartes et le serveur |
| **CSS** | les couleurs et la mise en page |

Toute l'application est ainsi écrite en **Julia**, avec un peu de CSS pour l'apparence.
"""

#%% md id=flux bg=midnight
@md"""
## 🔄 Du clic à l'affichage

![Trajet des données](images_presentation/schema_flux.png){width=100%}

Quand on clique, les valeurs des **curseurs** sont utilisées par la simulation. Celle-ci met à jour des **observables**, des valeurs surveillées : chaque changement **redessine** automatiquement la partie concernée, sans recharger la page.
"""

#%% md id=code bg=midnight
@md"""
## 💻 Un extrait de code

```julia
progression = map(sim.progression, sim.alerte_prog) do p, alerte
    couleur = alerte ? "linear-gradient(90deg,#f43f5e,#fb923c)" :
                       "linear-gradient(90deg,#7c5cff,#38bdf8)"
    barre(p, couleur; style="margin-bottom:18px")
end
```

La fonction `map` **surveille** deux valeurs : l'avancement et l'alerte. Dès que l'une change, la barre est reconstruite. Sa couleur est **violet et bleu** en temps normal, **rouge et orange** en cas d'alerte.
"""

#%% md id=limites bg=midnight
@md"""
## 🔍 Les limites observées

::: incremental
- Le **total** des vivants et des décès dépasse la population de départ : ce point reste **à vérifier** dans le modèle
- Le **journal** annonce un pic passé au jour 1, alors que le maximum arrive au **jour 24**
- La **grille** est légèrement coupée en haut et à droite
- La **légende** des courbes est peu lisible sur le fond foncé
:::
"""

#%% md id=pistes bg=midnight
@md"""
## 🚀 Les améliorations possibles

**Comparer** deux simulations sur le même graphique permettrait de voir immédiatement l'effet d'une mesure.

**Répéter** une simulation plusieurs fois et calculer une moyenne réduirait l'influence du hasard.

**Exporter** les résultats dans un fichier faciliterait leur analyse dans un rapport.

Enfin, **corriger** les limites précédentes rendrait l'application plus fiable.
"""

#%% md id=conclusion bg=nebula
@md"""
## ✅ Conclusion

Epidemic Lab rend un modèle épidémiologique **visible et manipulable**. L'utilisateur choisit ses réglages, lance la simulation et suit ses effets sous quatre formes : des **chiffres**, une **grille**, des **courbes** et un **journal**.

L'exemple étudié montre l'importance des **délais** : l'incubation retarde la montée, et la durée de la maladie explique le tournant du jour 25.
"""

#%% md id=fin bg=aurora layout=title
@md"""
# Merci ! 🙏

**Place à la démonstration et à vos questions**
"""

#%% md id=n_fin collapsed notes
@md"""
Démonstration : 80 personnes, 45 infectés, lancer, mettre en pause vers le jour 24 pour montrer le pic, puis reprendre.
"""

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 89fa3e64-c8f4-48d5-84e0-c316bdd0a193
#   format = 2
# ╚═╡

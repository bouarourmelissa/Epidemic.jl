try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% md id=titre
@md"""
# 🦠 Epidemic Lab

**Laboratoire de simulation d'une épidémie, modèle SEIRS**

Projet réalisé en Julia
"""

#%% md id=objectif
@md"""
## 🎯 À quoi sert l'interface ?

Elle permet de **simuler une épidémie** dans une population et de voir comment elle évolue.

On change les réglages, on lance la simulation, et on observe le résultat en direct.
"""

#%% md id=modele
@md"""
## 🔁 Le modèle SEIRS

| État | Signification |
|---|---|
| 🙂 **S** (sain) | peut être infecté |
| 😷 **E** (exposé) | infecté, mais la maladie n'est pas encore déclarée |
| 🤒 **I** (infecté) | malade et contagieux |
| 💪 **R** (rétabli) | immunisé pour un temps |

Après un certain temps, une personne rétablie redevient **saine** : S → E → I → R → S
"""

#%% md id=apercu
@md"""
## 🖥️ L'interface

- **À gauche** : les réglages et les boutons
- **À droite** : les résultats de la simulation

*Ajouter ici une capture d'écran de l'interface.*
"""

#%% md id=reglages
@md"""
## 🎛️ Les réglages

| Groupe | Curseurs |
|---|---|
| 🌍 Population | nombre de personnes, infectés au départ |
| 🦠 Virus | contagiosité, latence, durée d'infection, guérison, immunité |
| 🛡️ Protection | masques, vaccination, stratégie (classique ou protégée) |
| ⏱️ Rythme | vitesse, durée en jours |
"""

#%% md id=boutons
@md"""
## ▶️ Les boutons

- **LANCER** : démarre la simulation
- **PAUSE** : met en pause, puis reprend
"""

#%% md id=resultats
@md"""
## 📊 Les résultats

- Le **nombre de personnes** dans chaque état
- Le **pic d'infection**, le **jour du pic**, les **décès** et les **immunisés**
- Une **barre de progression**
- La **grille** de la population
- Le **journal** des événements
- La courbe d'**évolution**
"""

#%% md id=code
@md"""
## ⚙️ Comment c'est construit

L'interface web est faite avec **Bonito**, les graphiques avec **WGLMakie**.

Exemple : un curseur avec son nom et sa valeur.

```julia
function curseur(nom, plage, valeur)
    s = Bonito.Slider(plage; value=valeur)
    txt = map(v -> v isa Integer ? string(v) : string(round(Float64(v); digits=2)), s.value)
    return s, DOM.div(nom, DOM.span(txt; class="val"), s; class="ligne")
end
```
"""

#%% md id=conclusion
@md"""
## ✅ Conclusion

Epidemic Lab permet de **comparer des scénarios** : par exemple, lancer la simulation sans masques, puis avec beaucoup de masques, et comparer le pic d'infection.
"""

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = ebdfa87d-9336-462b-b2b8-9aedb0ab5451
#   format = 2
# ╚═╡

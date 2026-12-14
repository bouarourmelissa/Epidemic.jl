const NOMS = ["Sains", "Exposés", "Infectés", "Guéris"]
const COULEURS = [:deepskyblue, :orange, :crimson, :limegreen]
const FOND = RGBf(0.06, 0.08, 0.19)

# État d'un agent : 1 sain, 2 exposé, 3 infecté, 4 guéri
etat(a) = Int(a.status) + 1

# Nombre d'agents par état -> [sains, exposés, infectés, guéris]
compter(model) = [count(a -> etat(a) == i, allagents(model)) for i in 1:4]

# Crée le modèle à partir des curseurs de la page
function creer_modele(ctrl)
    n = Int(ctrl.s_agents.value[])
    mode = string(ctrl.strategy.value[]) == "Classique" ?
           Epidemic.BasicTransmission : Epidemic.ProtectedTransmission
    return initialize_model(
        n_agents=n,
        initial_infected=min(Int(ctrl.s_inf.value[]), n),
        infectiousness=ctrl.s_contag.value[],
        latency_period=Int(ctrl.s_lat.value[]),
        duration=Int(ctrl.s_duree.value[]),
        chance_recover=ctrl.s_gue.value[],
        immunity_duration=Int(ctrl.s_imm.value[]),
        birth_rate=ctrl.s_naiss.value[],
        mask_probability=ctrl.s_mask.value[],
        vaccination_probability=ctrl.s_vac.value[],
        strategy=mode,
    )
end

# Avance d'un jour. Renvoie (maladie, vieillesse, naissances).
# agent_step! commence par vieillir l'agent : un agent disparu dont
# age + 1 >= max_age est mort de vieillesse, sinon de la maladie.
# Un id absent avant le pas est un nouveau-né.
function un_jour!(model)
    max_age = abmproperties(model).max_age
    avant = Dict(a.id => a.age for a in allagents(model))
    Agents.step!(model, 1)
    apres = Set(a.id for a in allagents(model))

    maladie = 0
    vieillesse = 0
    for (id, age) in avant
        id in apres && continue
        if age + 1 >= max_age
            vieillesse += 1
        else
            maladie += 1
        end
    end
    naissances = count(id -> !haskey(avant, id), apres)
    return (; maladie, vieillesse, naissances)
end

function creer_simulation(ctrl)

    # ----- Valeurs affichées sur la page -----
    compte = Observable([0, 0, 0, 0])
    indic = Observable(["0", "-", "0", "0 %"])   # pic, jour du pic, décès total, immunisés
    demo = Observable(["0", "0", "0"])           # naissances, décès maladie, décès vieillesse
    progression = Observable(0.0)
    alerte_prog = Observable(false)
    lignes = Observable(String[])                # journal
    statut = Observable("En attente du lancement")
    erreur = Observable("")

    # ----- Grille des agents -----
    pts = Observable(Point2f[])
    cols = Observable(Int[])
    fig1 = Figure(size=(700, 540), backgroundcolor=:transparent)
    ax = Axis(fig1[1, 1]; aspect=DataAspect(), backgroundcolor=FOND)
    hidedecorations!(ax)
    scatter!(ax, pts; color=cols, colormap=COULEURS, colorrange=(1, 4), markersize=14)

    # ----- Courbes -----
    courbes = [Observable(Point2f[]) for _ in 1:4]
    pic_pt = Observable(Point2f[])               # position de l'étoile sur le pic
    fig2 = Figure(size=(1020, 300), backgroundcolor=:transparent)
    ax2 = Axis(fig2[1, 1]; xlabel="Jour", ylabel="Personnes", backgroundcolor=FOND)
    for i in 1:4
        lines!(ax2, courbes[i]; color=COULEURS[i], linewidth=3, label=NOMS[i])
    end
    scatter!(ax2, pic_pt; marker=:star5, markersize=20, color=:white,
        strokewidth=2, strokecolor=:crimson)
    axislegend(ax2; position=:rt)

    # ----- Suivi -----
    en_cours, pause, stop = Ref(false), Ref(false), Ref(false)
    pic, jour_pic = Ref(0), Ref(0)    # plus grand nombre d'infectés et son jour
    deja = Set{Symbol}()              # événements déjà notés dans le journal

    # Ajoute un message au journal (8 lignes maximum)
    function noter!(msg)
        l = copy(lignes[])
        push!(l, msg)
        length(l) > 8 && popfirst!(l)
        lignes[] = l
    end

    # Note un message une seule fois
    function une_fois!(cle, msg)
        cle in deja && return
        push!(deja, cle)
        noter!(msg)
    end

    # Met l'écran à jour pour un jour donné et renvoie les effectifs
    # mm = décès maladie, mv = décès vieillesse, nn = naissances (cumulés)
    function afficher(model, jour, mm, mv, nn, nj)
        agents = collect(allagents(model))
        pts[] = [Point2f(a.pos...) for a in agents]
        cols[] = [etat(a) for a in agents]

        c = compter(model)
        total = max(sum(c), 1)
        compte[] = c
        for i in 1:4
            courbes[i][] = push!(courbes[i][], Point2f(jour, c[i]))
        end
        reset_limits!(ax2)

        # Pic : un nouveau maximum annule l'annonce précédente
        if c[3] > pic[]
            pic[] = c[3]; jour_pic[] = jour
            pic_pt[] = [Point2f(jour, c[3])]
            delete!(deja, :pic)
        elseif pic[] > 0 && c[3] <= 0.8 * pic[]      # recul d'au moins 20 %
            une_fois!(:pic, "Jour $jour : le pic est passé ($(pic[]) infectés au jour $(jour_pic[])).")
        end

        # Journal
        jour == 0 && noter!("Jour 0 : départ avec $(c[3]) infectés sur $total personnes.")
        c[3] > 0.3 * total && une_fois!(:alerte, "Jour $jour : alerte, plus de 30 % d'infectés !")
        nn > 0 && une_fois!(:naiss, "Jour $jour : première naissance.")
        mm > 0 && une_fois!(:deces, "Jour $jour : premier décès dû à la maladie.")
        mv > 0 && une_fois!(:vieux, "Jour $jour : premier décès de vieillesse.")

        indic[] = ["$(pic[])", pic[] > 0 ? "$(jour_pic[])" : "-",
                   "$(mm + mv)", "$(round(Int, 100 * c[4] / total)) %"]
        demo[] = ["$nn", "$mm", "$mv"]
        progression[] = 100 * jour / nj
        alerte_prog[] = c[3] > 0.3 * total
        statut[] = "Jour $jour / $nj  -  Naissances : $nn  -  Décès : $mm maladie, $mv vieillesse"
        return c
    end

    # Lance une simulation complète
    function lancer()
        if en_cours[]                      # arrête l'ancienne simulation
            stop[] = true
            while en_cours[]
                sleep(0.05)
            end
        end
        stop[] = false; pause[] = false; en_cours[] = true

        try
            erreur[] = ""
            nj = Int(ctrl.s_jours.value[])
            model = creer_modele(ctrl)

            # Remise à zéro
            foreach(c -> c[] = Point2f[], courbes)
            pic_pt[] = Point2f[]; lignes[] = String[]
            pic[] = 0; jour_pic[] = 0; empty!(deja)
            mm, mv, nn = 0, 0, 0           # décès maladie, décès vieillesse, naissances
            n0 = nagents(model)

            for jour in 0:nj               # un tour de boucle = un jour
                while pause[] && !stop[]
                    sleep(0.1)
                end
                stop[] && break

                c = afficher(model, jour, mm, mv, nn, nj)

                # Invariant : vivants = départ + naissances - décès
                attendu = n0 + nn - mm - mv
                sum(c) == attendu ||
                    @warn "Invariant violé" jour vivants=sum(c) attendu=attendu

                if jour > 0 && c[2] + c[3] == 0    # plus aucun exposé ni infecté
                    noter!("Jour $jour : l'épidémie est terminée.")
                    statut[] = "Épidémie terminée au jour $jour  -  Naissances : $nn  -  Décès : $mm maladie, $mv vieillesse"
                    break
                end
                if jour == nj
                    statut[] = "Terminée  -  " * statut[]
                    break
                end

                r = un_jour!(model)
                mm += r.maladie
                mv += r.vieillesse
                nn += r.naissances
                sleep(0.6 / ctrl.s_vit.value[])
            end
        catch e
            erreur[] = "Erreur : " * sprint(showerror, e)
            statut[] = "La simulation a échoué"
            showerror(stderr, e, catch_backtrace())
        finally
            en_cours[] = false
        end
    end

    return (; compte, indic, demo, progression, alerte_prog, lignes, statut, erreur,
             fig1, fig2, lancer, pause, en_cours)
end

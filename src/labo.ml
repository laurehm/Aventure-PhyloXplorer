open Types
open Json
open Phylo

let especes_trouvees = ref (charger_especes ())
let individus_trouvees = ref (charger_individus ())


(* ajout espèce trouvée *)
let ajouter_espece adn =
  let nouvelle_espece = {id = 0; adn; nom = None; caracteristiques = []; nombre = 0 } in
  especes_trouvees := nouvelle_espece :: !especes_trouvees

let sauvegarder_especes  fichier=
  let json = `List (List.map (fun (esp : espece) ->
    `Assoc [
      ("id", `Int  esp.id);
      ("adn", `String esp.adn);
      ("nom", `String (Option.value esp.nom ~default:"Inconnu"));
      ("caracteristiques", `List (List.map (fun c -> `String c) esp.caracteristiques));
      ("nombre", `Int esp.nombre)
    ]
  ) !especes_trouvees) in
  Yojson.Basic.to_file fichier json

let sauvegarder_individus fichier  =
  let json =
    `List (List.map (fun (ind : individu ) ->
      `Assoc [
        ("id",      `Int  ind.id);
        ("observe", `String ind.observe)
      ]
    ) !individus_trouvees)
  in
  Yojson.Basic.to_file fichier json

  
let ajouter_nouvelle_espece (ind: individu) =
  match fetch_species_info ind.id with
  | Some (dna, chars) ->
      let new_esp = {
        id               = ind.id;
        adn              = dna;
        nom              = Some "";       
        caracteristiques = chars;
        nombre           = 1         
      } in
      especes_trouvees := new_esp :: !especes_trouvees;
      sauvegarder_especes "resources/json/especes.json";
      Ok new_esp
  | None ->
      Error ("Pas d'entrée dans species.json pour id = "
             ^ string_of_int ind.id)


(* fonction pour définir le nom et caractéristiques d'une espèce *)
let nommer_espece espece nouveau_nom  =
  espece.nom <- Some nouveau_nom




let arbre_phylo = ref (
  try Some (json_to_phylo_tree (Yojson.Basic.from_file "resources/json/arbre_phylo.json"))
  with _ -> None
)

let ajouter_espece_upgma espece =
  print_endline "ajout a l'abre";
  especes_trouvees := List.filter (fun e -> e.adn <> espece.adn) !especes_trouvees;
  sauvegarder_especes "resources/json/especes.json";
  let nouveau_arbre =
    match !arbre_phylo with
    | None -> Feuille espece
    | Some arbre_existant ->
        let rec extraire_especes arbre =
          match arbre with
          | Feuille e -> [e]
          | Noeud (g, d, _,_) -> extraire_especes g @ extraire_especes d
        in
        let toutes_especes = espece :: extraire_especes arbre_existant in
        upgma toutes_especes
  in

  arbre_phylo := Some nouveau_arbre;
  sauvegarder_arbre_json nouveau_arbre ;
  match !arbre_phylo with
  | None -> print_endline "Pas d’arbre chargé (fichier absent ou invalide)."
  | Some _ -> print_endline "Arbre chargé avec succès."

(* Parcours de l’arbre non-optionnel *)
let rec espece_dans_arbre_nonopt (cible : espece) (arbre : phylo_tree) : bool =
  match arbre with
  | Feuille esp ->
      esp.id = cible.id
  | Noeud (gauche, droite, _, _) ->
      espece_dans_arbre_nonopt cible gauche
      || espece_dans_arbre_nonopt cible droite

(* Version « optionnelle » *)
let espece_dans_arbre (cible : espece) (arbre_opt : phylo_tree option) : bool =
  match arbre_opt with
  | None       -> false
  | Some arbre -> espece_dans_arbre_nonopt cible arbre






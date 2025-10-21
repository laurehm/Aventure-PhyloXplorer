[@@@ocaml.warning "-27"]

open Yojson.Basic
open Yojson.Basic.Util
open Types

let outil_to_string = function
  | CANNE_A_PECHE -> "CANNE_A_PECHE"
  | HACHE -> "HACHE"
  | SCIE -> "SCIE"
  | AXE -> "AXE"
  | SAW -> "SAW"
  | MAGNIFING_GLASS -> "MAGNIFING_GLASS"

let string_to_outil = function
  | "CANNE_A_PECHE" -> CANNE_A_PECHE
  | "HACHE" -> HACHE
  | "SCIE" -> SCIE
  | "AXE" -> AXE
  | "SAW" -> SAW
  | "MAGNIFING_GLASS" -> MAGNIFING_GLASS
  | _ -> failwith "Outil inconnu"


exception ActionTrouvee of action

let action_of_string code action_list =
  try
    for i = 0 to List.length action_list - 1 do
      let ac = List.nth action_list i in
      if ac.code = code then
        raise (ActionTrouvee ac) 
    done;
    failwith "Action inconnue"
  with
  | ActionTrouvee ac -> ac 
  
let sauvegarder_sac sac =
  let json = `List (List.map (fun (outil, quantite) -> 
    `Assoc [("outil", `String (outil_to_string outil)); ("quantite", `Int quantite)]
  ) sac) in
  let oc = open_out "resources/json/sac.json" in
  pretty_to_channel oc json;
  close_out oc;
  print_endline "Sac sauvegardé dans sac.json"

let charger_sac () =
  try
    let json = Yojson.Basic.from_file "resources/json/sac.json" in
    match json with
    | `List objets_json -> 
        List.map (fun obj ->
          match obj with
          | `Assoc [("outil", `String o); ("quantite", `Int q)] -> (string_to_outil o, q)
          | _ -> failwith "Format JSON invalide"
        ) objets_json
    | _ -> failwith "Format JSON invalide"
  with _ -> []

let sauvegarder_outils outils =
  let json = `List (List.map (fun (pos, outil) ->
    `Assoc [
      ("x", `Int pos.x);
      ("y", `Int pos.y);
      ("outil", `String (outil_to_string outil))
    ]
  ) outils) in
  let oc = open_out "resources/json/outils.json" in
  pretty_to_channel oc json;
  close_out oc;
  print_endline "Outils sauvegardés dans outils.json"

let charger_outils () =
  try
    let json = Yojson.Basic.from_file "resources/json/outils.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              let x = match List.assoc "x" props with
                      | `Int v -> v
                      | _ -> failwith "format invalide" in
              let y = match List.assoc "y" props with
                      | `Int v -> v
                      | _ -> failwith "format invalide" in
              let outil_str = match List.assoc "outil" props with
                              | `String s -> s
                              | _ -> failwith "format invalide" in
              ({ x; y }, string_to_outil outil_str)
          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"
  with _ ->
    (* Liste par défaut *)
    [
      ({ x = 7; y = 7 }, CANNE_A_PECHE);
      ({ x = 10; y = 8 }, HACHE);
      ({ x = 0; y = 12 }, SCIE);
    ]

let charger_map id map_elements_list actions_list = 
  let direction_of_string s =
    match s with
    | "NORD" -> NORD
    | "EST" -> EST
    | "SUD" -> SUD
    | "OUEST" -> OUEST
    | _ -> failwith ("Catégorie inconnue : " ^ s)
  in

  try
    let json = Yojson.Basic.from_file ("resources/json/map/" ^ (string_of_int id) ^ ".json") in

    match json with
    | `Assoc att ->
        (* id *)
        let id = match List.assoc "id" att with
                | `Int v -> v
                | _ -> failwith "id : format invalide" in
        (* width *)
        let width = match List.assoc "width" att with   
                | `Int v -> v
                | _ -> failwith "width : format invalide" in
        (* height *)
        let height = match List.assoc "height" att with
                | `Int v -> v
                | _ -> failwith "height : format invalide" in
        (* background_color *)
        let background_color = match List.assoc "background_color" att with
                | `Assoc pos ->
                  (* r *)
                  let r = match List.assoc "r" pos with
                          | `Int v -> v
                          | _ -> failwith "r : format invalide" in
                          
                  (* g *)
                  let g = match List.assoc "g" pos with
                          | `Int v -> v
                          | _ -> failwith "g : format invalide" in

                  (* b *)
                  let b = match List.assoc "b" pos with
                          | `Int v -> v
                          | _ -> failwith "b : format invalide" in

                  Raylib.Color.create r g b 255
              | _ -> failwith "current_position : format invalide" in
        (* elements *)
        let elements = match List.assoc "elements" att with
              | `List elems -> 
                  (* [ *)
                  List.concat_map (fun elem ->
                    match elem with
                    | `Assoc props ->
                        (* name *)
                        let name = match List.assoc "name" props with
                            | `String s -> s
                            | _ -> failwith "name : format invalide" in
                        (* locations *)
                        let locations = match List.assoc "locations" props with
                            | `List locs -> 
                                (* [ *)
                                List.map (fun loc ->
                                  match loc with
                                  | `Assoc props ->
                                      (* x *)
                                      let x = match List.assoc "x" props with
                                              | `Int v -> v
                                              | _ -> failwith "format invalide" in
                                              
                                      (* y *)
                                      let y = match List.assoc "y" props with
                                              | `Int v -> v
                                              | _ -> failwith "format invalide" in

                                      { x = x; y = y; }
                                  | _ -> failwith "loc : format invalide"
                                ) locs
                                (* ] *)
                            | _ -> failwith "locations : format invalide" in

                        let e_type_ref = match List.find_opt (fun el -> el.name = name) map_elements_list with
                          | Some el -> el
                          | None -> failwith ("Type inconnu : " ^ name) in
 
                        List.map (fun x -> { e_type = e_type_ref; loc = x}) locations
                    | _ -> failwith "element : format invalide" 
                  ) elems
                  (* ] *)
              | _ -> failwith "elements : format invalide" in

        (* exit_locations *)
        let exit_locations = match List.assoc "exit_locations" att with
            | `List locs -> 
                (* [ *)
                List.map (fun loc ->
                  match loc with
                  | `Assoc props ->
                      (* id *)
                      let to_map_id = match List.assoc "to_map_id" props with
                          | `Int v -> v
                          | _ -> failwith "format invalide" in

                      (* direction *)
                      let direction = match List.assoc "direction" props with
                          | `String s -> direction_of_string s
                          | _ -> failwith "format invalide" in
                              
                      (* from *)
                      let from_case = match List.assoc "from" props with
                          | `Assoc pos ->
                            (* x *)
                            let x = match List.assoc "x" pos with
                                    | `Int v -> v
                                    | _ -> failwith "x : format invalide" in
                                    
                            (* y *)
                            let y = match List.assoc "y" pos with
                                    | `Int v -> v
                                    | _ -> failwith "y : format invalide" in

                            { x = x; y = y; }

                          | _ -> failwith "from_case : format invalide" in

                      (* to *)
                      let to_case = match List.assoc "to" props with
                          | `Assoc pos ->
                            (* x *)
                            let x = match List.assoc "x" pos with
                                    | `Int v -> v
                                    | _ -> failwith "x : format invalide" in
                                    
                            (* y *)
                            let y = match List.assoc "y" pos with
                                    | `Int v -> v
                                    | _ -> failwith "y : format invalide" in

                            { x = x; y = y; }

                          | _ -> failwith "to_case : format invalide" in

                      { to_map_id = to_map_id; direction = direction;
                          from_case = from_case; to_case = to_case}

                  | _ -> failwith "loc : format invalide"
                ) locs
                (* ] *)
            | _ -> failwith "exit_locations : format invalide" in

        { id = id; width = width; height = height; background_color = background_color;
          elements_occ = elements; exit_locations = exit_locations }
    | _ -> failwith "Format JSON invalide";

  with exn ->
    failwith ("Impossible de changer la map " ^ (string_of_int id) ^ " : " ^ Printexc.to_string exn)

let charger_map_elements actions_list =
  try
    let json = Yojson.Basic.from_file "resources/json/map_elements.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              (* name *)
              let name = match List.assoc "name" props with
                      | `String s -> s
                      | _ -> failwith "name : format invalide" in

              (* name_displayed *)
              let name_displayed = match List.assoc "name_displayed" props with
                      | `String s -> s
                      | _ -> failwith "name_displayed : format invalide" in

              (* tools *)
              let tools = match List.assoc "tools" props with
                      | `List tls -> 
                          (* [ *)
                          List.map (fun tl ->
                            match tl with
                              | `String s -> string_to_outil s
                              | _ -> failwith "tool : format invalide"
                          ) tls
                          (* ] *)
                      | _ -> failwith "tools : format invalide" in

              (* actions *)
              let actions = match List.assoc "actions" props with
                      | `List acs -> 
                          List.map (fun ac ->
                            match ac with
                            | `String s -> action_of_string s actions_list
                            | _ -> failwith "action : format invalide"
                          ) acs
                      | _ -> failwith "actions : format invalide" in
              
              (* image_path *)
              let image_path = match List.assoc "image_path" props with
                      | `String s -> s
                      | _ -> failwith "image_path : format invalide" in

              (* can_be_cross *)
              let can_be_cross = match List.assoc "can_be_cross" props with
                      | `Bool b -> b
                      | _ -> failwith "can_be_cross : format invalide" in

              { name = name; e_name_displayed = name_displayed; actions = actions ; tools = tools;
                      image_path = image_path; can_be_cross = can_be_cross }
          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"

  with _ ->
    failwith ("Impossible de changer \"map_elements.json\"")

let charger_actions () =
  try
    let json = Yojson.Basic.from_file "resources/json/actions.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              let id = match List.assoc "id" props with
                      | `String s -> s
                      | _ -> failwith "id : format invalide" in
              let name_displayed = match List.assoc "name_displayed" props with
                      | `String s -> s
                      | _ -> failwith "name_displayed : format invalide" in
              let action_description = match List.assoc "action_description" props with
                      | `String s -> s
                      | _ -> failwith "action_description : format invalide" in
              { code = id; a_name_displayed = name_displayed; action_description = action_description }
          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"

  with _ ->
    failwith ("Impossible de changer \"actions.json\"")

let fetch_species_info id =
  try
    let json = from_file "resources/json/species.json" in
    json
    |> to_list
    |> List.find_opt (fun obj ->
         match obj |> member "id" with
         | `Int n when n = id -> true
         | _ -> false)
    |> Option.map (fun obj ->
         let dna = obj |> member "dna" |> to_string in
         let chars =
           obj
           |> member "characteristics"
           |> to_list
           |> List.map to_string
         in
         (dna, chars))
  with _ ->
    None


let charger_game_proprieties () =
  try
    let json = Yojson.Basic.from_file "resources/json/game_proprieties.json" in

    match json with
    | `Assoc props ->
        let map_count = match List.assoc "map_count" props with
          | `Int v -> v
          | _ -> failwith "map_count : format invalide" in

        let screen_width = match List.assoc "screen_width" props with
          | `Int v -> v
          | _ -> failwith "screen_width : format invalide" in

        let screen_height = match List.assoc "screen_height" props with
          | `Int v -> v
          | _ -> failwith "screen_height : format invalide" in

        let grille_width = match List.assoc "grille_width" props with
          | `Int v -> v
          | _ -> failwith "grille_width : format invalide" in

        let grille_height = match List.assoc "grille_height" props with
          | `Int v -> v
          | _ -> failwith "grille_height : format invalide" in

        let taille_case = match List.assoc "taille_case" props with
          | `Int v -> v
          | _ -> failwith "taille_case : format invalide" in

        let fps = match List.assoc "fps" props with
          | `Int v -> v
          | _ -> failwith "fps : format invalide" in

        let speed_modifier = match List.assoc "speed_modifier" props with
          | `Float v -> v
          | _ -> failwith "speed_modifier : format invalide" in

        let frames_speed = match List.assoc "frames_speed" props with
          | `Int v -> v
          | _ -> failwith "frames_speed : format invalide" in

        let walk_duration = int_of_float ((float_of_int fps) *. speed_modifier) in

        { map_count = map_count; screen_width = screen_width; screen_height = screen_height;
          grille_width = grille_width; grille_height = grille_height; taille_case = taille_case;
          fps = fps; speed_modifier = speed_modifier; frames_speed = frames_speed;
          walk_duration = walk_duration }
    
    | _ -> failwith "Format JSON invalide"

  with _ ->
    failwith ("Impossible de changer \"game_proprieties.json\"")

let charger_player_save () = 
  let direction_of_string s =
    match s with
    | "NORD" -> NORD
    | "EST" -> EST
    | "SUD" -> SUD
    | "OUEST" -> OUEST
    | _ -> failwith ("Catégorie inconnue : " ^ s)
  in

  try
    let json = Yojson.Basic.from_file "resources/json/saves/player_save.json" in
    match json with
    | `Assoc props ->
        let current_map_id = match List.assoc "current_map_id" props with
          | `Int v -> v
          | _ -> failwith "current_map_id : format invalide" in

        let current_position = match List.assoc "current_position" props with
          | `Assoc pos ->
              (* x *)
              let x = match List.assoc "x" pos with
                      | `Int v -> v
                      | _ -> failwith "x : format invalide" in
                      
              (* y *)
              let y = match List.assoc "y" pos with
                      | `Int v -> v
                      | _ -> failwith "y : format invalide" in

              { x = x; y = y; }
          | _ -> failwith "current_position : format invalide" in

        let current_direction = match List.assoc "current_direction" props with
          | `String s -> direction_of_string s
          | _ -> failwith "current_direction : format invalide" in

        { current_map_id = current_map_id; current_position = current_position; 
          current_direction = current_direction; }

    | _ -> failwith "Format JSON invalide"    

  with _ ->
    failwith ("Impossible de changer \"game_proprieties.json\"")

let sauvegarder_player_save (ps : player_save) =
  let string_of_direction d =
    match d with
    | NORD -> "NORD"
    | EST -> "EST"
    | SUD -> "SUD"
    | OUEST -> "OUEST"
  in

  let to_json ps : Yojson.Basic.t =
    `Assoc [
      ("current_map_id", `Int ps.current_map_id);
      ("current_position", `Assoc [
        ("x", `Int ps.current_position.x);
        ("y", `Int ps.current_position.y)
      ]);
      ("current_direction", `String (string_of_direction ps.current_direction))
    ]
  in

  let filename = "resources/json/saves/player_save.json" in
  let json = to_json ps in

  let oc = open_out filename in
  output_string oc (Yojson.Basic.pretty_to_string json);
  close_out oc

let charger_especes ()=
  try
    let json = Yojson.Basic.from_file "resources/json/especes.json" in
    json |> to_list |> List.map (fun espece_json ->
      {
        id = espece_json |> member "id" |> to_int;
        adn = espece_json |> member "adn" |> to_string;
        nom = Some (espece_json |> member "nom" |> to_string);
        caracteristiques = espece_json |> member "caracteristiques" |> to_list |> List.map to_string;
        nombre = espece_json |> member "nombre" |> to_int;
      }
    )
  with
  | _ -> []
let charger_individus () : individu list =
  try
    let json = Yojson.Basic.from_file "resources/json/individus.json" in
    json
    |> Yojson.Basic.Util.to_list
    |> List.map (fun indiv_json ->
         let id =
           match Yojson.Basic.Util.member "id" indiv_json with
           | `Int n -> n
           | _ -> failwith "charger_individus : champ « id » manquant ou non-entier"
         in
         let observe =
           match Yojson.Basic.Util.member "observe" indiv_json with
           | `String s -> s
           | _ -> failwith "charger_individus : champ « observe » manquant ou non-chaîne"
         in
         { id; observe }
       )
  with
  | Sys_error _ | Yojson.Json_error _ -> []

let rec phylo_tree_to_json (tree : phylo_tree) : Yojson.Basic.t =
  match tree with
  | Feuille e ->
    `Assoc [
      ("type", `String "Feuille");
      ("id", `Int e.id);
      ("adn", `String e.adn);
      ("nom", match e.nom with Some n -> `String n | None -> `Null);
      ("caracteristiques", `List (List.map (fun s -> `String s) e.caracteristiques));
      ("nombre", `Int e.nombre)
    ]
  | Noeud (g, d, dist,espece_hypthetique) ->
    `Assoc [
      ("type", `String "Noeud");
      ("distance", `Float dist);
      ("gauche", phylo_tree_to_json g);
      ("droite", phylo_tree_to_json d);
      ("espece_hypothetique",`String espece_hypthetique)
    ]

let sauvegarder_arbre_json (arbre : phylo_tree)  =
  let json = phylo_tree_to_json arbre in
  Yojson.Basic.to_file "resources/json/arbre_phylo.json" json



let rec json_to_phylo_tree (json : Yojson.Basic.t) : phylo_tree =
  match json with
  | `Assoc props -> (
    match List.assoc "type" props with
    | `String "Feuille" ->
      let id = match List.assoc "id" props with
        | `Int n -> n
        | _ -> failwith "Feuille: id « id » manquant ou incorrect" in
      let adn = match List.assoc "adn" props with `String s -> s | _ -> failwith "adn" in
      let nom = match List.assoc "nom" props with
        | `String s -> Some s
        | `Null -> None
        | _ -> failwith "nom"
      in
      let caracteristiques = match List.assoc "caracteristiques" props with
        | `List lst -> List.map (function `String s -> s | _ -> failwith "car") lst
        | _ -> failwith "caracteristiques"
      in
      let nombre = match List.assoc "nombre" props with
        | `Int n -> n
        | _ -> failwith "Feuille: champ « nombre » manquant ou incorrect"
      in
      Feuille {id; adn; nom; caracteristiques;nombre }
    | `String "Noeud" ->
      let distance = match List.assoc "distance" props with `Float f -> f | _ -> failwith "distance" in
      let gauche = json_to_phylo_tree (List.assoc "gauche" props) in
      let droite = json_to_phylo_tree (List.assoc "droite" props) in
      let especes_hypothetique =  match List.assoc "espece_hypothetique" props with
      | `String s -> s
      | _ -> failwith "Noeud: champ « espece_hypothetique » manquant ou incorrect" in
      Noeud (gauche, droite, distance,especes_hypothetique)
    | _ -> failwith "type invalide"
  )
  | _ -> failwith "format JSON invalide"

let charger_characteristics () =
  let characteristic_category_of_string str =
    match String.lowercase_ascii str with
    | "physical" -> PHYSICAL
    | "biological" -> BIOLOGICAL
    | "behavioral" -> BEHAVIORAL
    | _ -> failwith ("Catégorie inconnue : " ^ str)
  in

  let parse_category cat_name json =
    let cat = match List.assoc cat_name json with
      | `List chrs -> chrs
      | _ -> failwith (cat_name ^ " : format invalide")
    in
    List.flatten (
      List.map (fun chr ->
        match chr with
        | `Assoc elms ->
            let sub_category = match List.assoc "sub_category" elms with
              | `String s -> s
              | _ -> failwith "sub_category : format invalide"
            in
            let items = match List.assoc "items" elms with
              | `List its -> its
              | _ -> failwith "items : format invalide"
            in
            List.map (fun it ->
              match it with
              | `Assoc props ->
                  let id = match List.assoc "id" props with
                    | `String s -> s
                    | _ -> failwith "id : format invalide"
                  in
                  let desc = match List.assoc "desc" props with
                    | `String s -> s
                    | _ -> failwith "desc : format invalide"
                  in
                  {
                    category = characteristic_category_of_string cat_name;
                    sub_category = sub_category;
                    id = id;
                    desc = desc;
                  }
              | _ -> failwith "it : format invalide"
            ) items
        | _ -> failwith "action : format invalide"
      ) cat
    )
  in

  try
    let json = Yojson.Basic.from_file "resources/json/characteristics.json" in
    match json with
    | `Assoc [("characteristics", `Assoc props)] ->
        let all_categories = ["physical"; "biological"; "behavioral"] in
        List.flatten (List.map (fun cat -> parse_category cat props) all_categories)
    | _ -> failwith "Format JSON invalide"
  with _ ->
    failwith "Impossible de charger \"characteristics.json\""

let charger_species (all_characteristics : characteristic list) =
  try
    let json = Yojson.Basic.from_file "resources/json/species.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              let s_id = match List.assoc "id" props with
                      | `Int v -> v
                      | _ -> failwith "id : format invalide" in
              let dna = match List.assoc "dna" props with
                      | `String s -> s
                      | _ -> failwith "dna : format invalide" in
              let presence_rate = match List.assoc "presence_rate" props with
                      | `Float v -> v
                      | _ -> failwith "presence_rate : format invalide" in

              let characteristics = match List.assoc "characteristics" props with
                      | `List chrs -> 
                          List.map (fun chr ->
                            match chr with
                            | `String s -> (
                                try
                                  List.find (fun el -> el.id = s) all_characteristics
                                with Not_found ->
                                  failwith ( s ^ " introuvable")
                              )
                            | _ -> failwith "characteristic : format invalide"
                          ) chrs
                      | _ -> failwith "characteristics : format invalide" in

              { s_id = s_id; dna = dna; characteristics = characteristics;
                presence_rate = presence_rate }

          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"

  with e ->
    let msg = Printexc.to_string e in
    failwith ("Erreur lors du chargement de 'species.json' : " ^ msg)

let charger_player_species species_list =
  try
    let json = Yojson.Basic.from_file "resources/json/saves/player_species.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              let static = match List.assoc "id" props with
                      | `Int v -> (
                          try
                            List.find (fun el -> el.s_id = v) species_list
                          with Not_found ->
                            failwith ("id="^ string_of_int v ^" introuvable")
                        )
                      | _ -> failwith "id : format invalide" in
              let discovered = match List.assoc "discovered" props with
                      | `Bool b -> b
                      | _ -> failwith "discovered : format invalide" in
              let given_name = match List.assoc "given_name" props with
                      | `String s -> s
                      | _ -> failwith "given_name : format invalide" in
              let characteristics = match List.assoc "characteristics" props with
                      | `List chrs -> 
                          List.map (fun chr ->
                            match chr with
                            | `Assoc props ->
                                let chara_id = match List.assoc "id" props with
                                        | `String s -> s
                                        | _ -> failwith "id : format invalide" in

                                let discovered = match List.assoc "discovered" props with
                                        | `Bool b -> b
                                        | _ -> failwith "discovered : format invalide" in

                                { chara_id = chara_id; discovered = discovered }
                            | _ -> failwith "chr : format invalide"
                          ) chrs
                      | _ -> failwith "characteristics : format invalide" in

              { static = static; discovered = discovered; given_name = given_name;
                characteristics = characteristics; }

          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"

  with _ ->
    failwith ("Impossible de changer 'player_species.json'")

let sauvegarder_player_species (species_list : player_species list) =
  let characteristic_to_json (c : species_characteristics) : Yojson.Basic.t =
    `Assoc [
      ("id", `String c.chara_id);
      ("discovered", `Bool c.discovered)
    ]
  in

  let species_to_json (ps : player_species) : Yojson.Basic.t =
    `Assoc [
      ("id", `Int ps.static.s_id);
      ("discovered", `Bool ps.discovered);
      ("given_name", `String ps.given_name);
      ("characteristics", `List (List.map characteristic_to_json ps.characteristics))
    ]
  in

  let json = `List (List.map species_to_json species_list) in
  let filename = "resources/json/saves/player_species.json" in
  
  let oc = open_out filename in
  output_string oc (Yojson.Basic.pretty_to_string json);
  close_out oc

let charger_catching_history () =
  try
    let json = Yojson.Basic.from_file "resources/json/saves/catching_history.json" in
    match json with
    | `List list ->
        List.map (fun obj ->
          match obj with
          | `Assoc props ->
              let ch_id = match List.assoc "id" props with
                      | `Int v -> v
                      | _ -> failwith "id : format invalide" in
              let species_id = match List.assoc "species_id" props with
                      | `Int v -> v
                      | _ -> failwith "species_id : format invalide" in
              let date = match List.assoc "date" props with
                      | `String s -> s
                      | _ -> failwith "date : format invalide" in
              let current_age = match List.assoc "current_age" props with
                      | `Int v -> v
                      | _ -> failwith "current_age : format invalide" in
              let is_alive = match List.assoc "is_alive" props with
                      | `Bool b -> b
                      | _ -> failwith "is_alive : format invalide" in

              { ch_id = ch_id; species_id = species_id; date = date;
                current_age = current_age; is_alive = is_alive }

          | _ -> failwith "Format JSON invalide"
        ) list
    | _ -> failwith "Format JSON invalide"

  with _ ->
    failwith ("Impossible de changer 'catching_history.json'")

let sauvegarder_catching_history (catchings : catching list) =
  let to_json (c : catching) : Yojson.Basic.t =
    `Assoc [
      ("id", `Int c.ch_id);
      ("species_id", `Int c.species_id);
      ("date", `String c.date);
      ("current_age", `Int c.current_age);
      ("is_alive", `Bool c.is_alive)
    ]
  in

  let filename = "resources/json/saves/catching_history.json" in
  let json = `List (List.map to_json catchings) in

  let oc = open_out filename in
  output_string oc (Yojson.Basic.pretty_to_string json);
  close_out oc




[@@@ocaml.warning "-26"]

open Types

let safe_load_texture path =
  try Raylib.load_texture path
  with _ -> failwith ("Erreur : Impossible de charger " ^ path)
  
let get_all_textures () =
  {
    arbre                 = safe_load_texture "resources/map-elements/arbre.png";
    buisson               = safe_load_texture "resources/map-elements/buisson.png";
    flaque                = safe_load_texture "resources/map-elements/flaque.png";
    fleurs                = safe_load_texture "resources/map-elements/fleurs.png";
    grass                 = safe_load_texture "resources/map-elements/grass.png";
    mer                   = safe_load_texture "resources/map-elements/mer.png";
    point                 = safe_load_texture "resources/sprites/point.png";
    leaves                = safe_load_texture "resources/map-elements/leaves.png";
    mud                   = safe_load_texture "resources/map-elements/mud.png";
    pebbles               = safe_load_texture "resources/map-elements/pebbles.png";
    rock                  = safe_load_texture "resources/map-elements/rock.png";
    rushes                = safe_load_texture "resources/map-elements/rushes.png";
    trunk                 = safe_load_texture "resources/map-elements/trunk.png";
    to_n                  = safe_load_texture "resources/sprites/to_n.png";
    to_n_1                = safe_load_texture "resources/sprites/to_n_1.png";
    to_n_2                = safe_load_texture "resources/sprites/to_n_2.png";
    to_n_3                = safe_load_texture "resources/sprites/to_n_3.png";
    to_e                  = safe_load_texture "resources/sprites/to_e.png";
    to_e_1                = safe_load_texture "resources/sprites/to_e_1.png";
    to_e_2                = safe_load_texture "resources/sprites/to_e_2.png";
    to_e_3                = safe_load_texture "resources/sprites/to_e_3.png";
    to_s                  = safe_load_texture "resources/sprites/to_s.png";
    to_s_1                = safe_load_texture "resources/sprites/to_s_1.png";
    to_s_2                = safe_load_texture "resources/sprites/to_s_2.png";
    to_s_3                = safe_load_texture "resources/sprites/to_s_3.png";
    to_w                  = safe_load_texture "resources/sprites/to_w.png";
    to_w_1                = safe_load_texture "resources/sprites/to_w_1.png";
    to_w_2                = safe_load_texture "resources/sprites/to_w_2.png";
    to_w_3                = safe_load_texture "resources/sprites/to_w_3.png";
    hache                 = safe_load_texture "resources/outils/hache.png";
    scie                  = safe_load_texture "resources/outils/scie.png";
    canne_a_peche         = safe_load_texture "resources/outils/canne_a_peche.png";
    labo                  = safe_load_texture "resources/map-elements/labo-outside/labo.png";
    labo_f                = safe_load_texture "resources/map-elements/labo-inside/labo_f.png";
    labo_w                = safe_load_texture "resources/map-elements/labo-outside/labo_w.png";
    labo_ne               = safe_load_texture "resources/map-elements/labo-outside/labo_ne.png";
    labo_se               = safe_load_texture "resources/map-elements/labo-outside/labo_se.png";
    labo_sw               = safe_load_texture "resources/map-elements/labo-outside/labo_sw.png";
    labo_nw               = safe_load_texture "resources/map-elements/labo-outside/labo_nw.png";
    labo_entrance         = safe_load_texture "resources/map-elements/labo-outside/labo_entrance.png";
    arbre_interface       = safe_load_texture "resources/map-elements/labo-inside/arbre_interface.png";
    observation_interface = safe_load_texture "resources/map-elements/labo-inside/observation.png";
    especes_enregistrees  = safe_load_texture "resources/map-elements/labo-inside/espèces_enregistrées.png";
    stocker_especes       = safe_load_texture "resources/map-elements/labo-inside/stocker_especes.png";
    sp_1                  = safe_load_texture "resources/species/1.png";
    sp_2                  = safe_load_texture "resources/species/2.png";
    sp_3                  = safe_load_texture "resources/species/3.png";
    sp_4                  = safe_load_texture "resources/species/4.png";
    sp_5                  = safe_load_texture "resources/species/5.png";
    sp_6                  = safe_load_texture "resources/species/6.png";
    sp_7                  = safe_load_texture "resources/species/7.png";
    sp_8                  = safe_load_texture "resources/species/8.png";
    sp_9                  = safe_load_texture "resources/species/9.png";
    sp_10                  = safe_load_texture "resources/species/10.png";
    sp_11                  = safe_load_texture "resources/species/11.png";
    sp_12                  = safe_load_texture "resources/species/12.png";
    sp_13                  = safe_load_texture "resources/species/13.png";
    sp_14                  = safe_load_texture "resources/species/14.png";
    sp_15                  = safe_load_texture "resources/species/15.png";
    unknown               = safe_load_texture "resources/unknown.png"
  }


(* TODO : trouver une meilleure façon de faire *)
let get_texture name resources = 
  match (String.lowercase_ascii name) with 
  | "tree" -> resources.arbre
  | "buisson" -> resources.buisson
  | "flaque" -> resources.flaque
  | "flowers" -> resources.fleurs
  | "grass" -> resources.grass
  | "mer" -> resources.mer
  | "leaves" -> resources.leaves
  | "mud" -> resources.mud
  | "pebbles" -> resources.pebbles
  | "rock" -> resources.rock
  | "rushes" -> resources.rushes
  | "trunk" -> resources.trunk
  | "labo" -> resources.labo
  | "labo_f" -> resources.labo_f
  | "labo_w" -> resources.labo_w
  | "labo_ne" -> resources.labo_ne
  | "labo_se" -> resources.labo_se
  | "labo_sw" -> resources.labo_sw
  | "labo_nw" -> resources.labo_nw
  | "labo_entrance" -> resources.labo_entrance
  | "arbre_interface" -> resources.arbre_interface
  | "observation_interface" -> resources.observation_interface
  | "especes_enregistrees" -> resources.especes_enregistrees
  | "stocker_especes" -> resources.stocker_especes
  | "sp_1" -> resources.sp_1
  | "sp_2" -> resources.sp_2
  | "sp_3" -> resources.sp_3
  | "sp_4" -> resources.sp_4
  | "sp_5" -> resources.sp_5
  | "sp_6" -> resources.sp_6
  | "sp_7" -> resources.sp_7
  | "sp_8" -> resources.sp_8
  | "sp_9" -> resources.sp_9
  | "sp_10" -> resources.sp_10
  | "sp_11" -> resources.sp_11
  | "sp_12" -> resources.sp_12
  | "sp_13" -> resources.sp_13
  | "sp_14" -> resources.sp_14
  | "sp_15" -> resources.sp_15
  | _ -> resources.unknown

let unload_textures textures =
  let open Raylib in
  unload_texture textures.arbre;
  unload_texture textures.buisson;
  unload_texture textures.flaque;
  unload_texture textures.fleurs;
  unload_texture textures.grass;
  unload_texture textures.mer;
  unload_texture textures.point;
  unload_texture textures.leaves;
  unload_texture textures.mud;
  unload_texture textures.pebbles;
  unload_texture textures.rock;
  unload_texture textures.rushes;
  unload_texture textures.trunk;
  unload_texture textures.to_n;
  unload_texture textures.to_n_1;
  unload_texture textures.to_n_2;
  unload_texture textures.to_n_3;
  unload_texture textures.to_e;
  unload_texture textures.to_e_1;
  unload_texture textures.to_e_2;
  unload_texture textures.to_e_3;
  unload_texture textures.to_s;
  unload_texture textures.to_s_1;
  unload_texture textures.to_s_2;
  unload_texture textures.to_s_3;
  unload_texture textures.to_w;
  unload_texture textures.to_w_1;
  unload_texture textures.to_w_2;
  unload_texture textures.to_w_3;
  unload_texture textures.hache;
  unload_texture textures.scie;
  unload_texture textures.canne_a_peche;
  unload_texture textures.labo;
  unload_texture textures.labo_f;
  unload_texture textures.labo_w;
  unload_texture textures.labo_ne;
  unload_texture textures.labo_nw;
  unload_texture textures.labo_se;
  unload_texture textures.labo_sw;
  unload_texture textures.labo_entrance;
  unload_texture textures.arbre_interface;
  unload_texture textures.observation_interface;
  unload_texture textures.especes_enregistrees;
  unload_texture textures.stocker_especes;
  unload_texture textures.sp_1;
  unload_texture textures.sp_2;
  unload_texture textures.sp_3;
  unload_texture textures.sp_4;
  unload_texture textures.sp_5;
  unload_texture textures.sp_6;
  unload_texture textures.sp_7;
  unload_texture textures.sp_8;
  unload_texture textures.sp_9;
  unload_texture textures.sp_10;
  unload_texture textures.sp_11;
  unload_texture textures.sp_12;
  unload_texture textures.sp_13;
  unload_texture textures.sp_14;
  unload_texture textures.sp_15;
  unload_texture textures.unknown

let get_texture_scale height_to_reach texture =
  let open Raylib in
  let open Util in
  let height = f_of_i (Texture.height texture) in
  height_to_reach /. height

let draw_inventaire textures gv =
  let open Raylib in
  let screen_width = get_screen_width () in
  let screen_height = get_screen_height () in
  let slot_size = 50 in
  let spacing = 10 in
  let inv_width = (slot_size + spacing) * List.length gv.sac in
  let inv_x = (screen_width - inv_width) / 2 in
  let inv_y = screen_height - slot_size - 20 in

  draw_rectangle inv_x (inv_y - 10) inv_width (slot_size + 20) Color.lightgray;
  draw_rectangle_lines inv_x (inv_y - 10) inv_width (slot_size + 20) Color.black;

  List.iteri (fun i (outil, quantite) ->
    let item_x = inv_x + (i * (slot_size + spacing)) in
    let item_y = inv_y in
    draw_rectangle item_x item_y slot_size slot_size Color.darkgray;
    let texture =
      match outil with
      | CANNE_A_PECHE -> textures.canne_a_peche
      | HACHE -> textures.hache
      | SCIE -> textures.scie
      | _ -> textures.unknown
    in
    draw_texture_ex texture (Vector2.create (float_of_int item_x) (float_of_int item_y)) 0. 0.5 Color.white;
    draw_text (string_of_int quantite) (item_x + 40) (item_y + 30) 20 Color.white;
  ) gv.sac;
  ()

let draw_cases bg_color =
  let open Raylib in

  let t_case = Jeu.gameprop.taille_case in 
  
  Array.iteri (fun i ligne ->
    Array.iteri (fun j _ ->
      let curr_i = i*Jeu.gameprop.taille_case in
      let curr_j = j*Jeu.gameprop.taille_case in
      draw_rectangle curr_i curr_j (curr_i+t_case) (curr_j+t_case) Color.black;
      draw_rectangle (curr_i+2) (curr_j+2) (curr_i+t_case-2) (curr_j+t_case-2) bg_color;
    ) ligne
  ) Jeu.gamevar.grille

let draw_personnage textures = 
  let open Raylib in
  let open Jeu in

  let frames_speed_f = float_of_int Jeu.gameprop.frames_speed in
  let taille_case_f = float_of_int Jeu.gameprop.taille_case in

  let curr_x = (float_of_int gamevar.curr_pos.x) in
  let curr_y = (float_of_int gamevar.curr_pos.y) in
  let vector_curr = Vector2.create (curr_x *. taille_case_f) (curr_y *. taille_case_f) in

  if gamevar.curr_dir = NORD then (
    if gamevar.curr_chara_status = MOVING then (
      Vector2.set_y vector_curr ((Vector2.y vector_curr) -. ((taille_case_f)/.frames_speed_f) *. (float_of_int gamevar.curr_frame));
      
      match (gamevar.curr_frame mod 4) with 
      | 0 -> draw_texture_ex textures.to_n vector_curr 0. 1. Color.white
      | 1 -> draw_texture_ex textures.to_n_1 vector_curr 0. 1. Color.white
      | 2 -> draw_texture_ex textures.to_n_2 vector_curr 0. 1. Color.white
      | _ -> draw_texture_ex textures.to_n_3 vector_curr 0. 1. Color.white
    ) else (
      draw_texture_ex textures.to_n vector_curr 0. 1. Color.white
    )
  ) else if gamevar.curr_dir = EST then (
    if gamevar.curr_chara_status = MOVING then (
      Vector2.set_x vector_curr ((Vector2.x vector_curr) +. ((taille_case_f)/.frames_speed_f) *. (float_of_int gamevar.curr_frame));
      
      match (gamevar.curr_frame mod 4) with 
      | 0 -> draw_texture_ex textures.to_e vector_curr 0. 1. Color.white
      | 1 -> draw_texture_ex textures.to_e_1 vector_curr 0. 1. Color.white
      | 2 -> draw_texture_ex textures.to_e_2 vector_curr 0. 1. Color.white
      | _ -> draw_texture_ex textures.to_e_3 vector_curr 0. 1. Color.white
    ) else (
      draw_texture_ex textures.to_e vector_curr 0. 1. Color.white
    )
  ) else if gamevar.curr_dir = SUD then (
    if gamevar.curr_chara_status = MOVING then (
      Vector2.set_y vector_curr ((Vector2.y vector_curr) +. ((taille_case_f)/.frames_speed_f) *. (float_of_int gamevar.curr_frame));
      
      match (gamevar.curr_frame mod 4) with 
      | 0 -> draw_texture_ex textures.to_s vector_curr 0. 1. Color.white
      | 1 -> draw_texture_ex textures.to_s_1 vector_curr 0. 1. Color.white
      | 2 -> draw_texture_ex textures.to_s_2 vector_curr 0. 1. Color.white
      | _ -> draw_texture_ex textures.to_s_3 vector_curr 0. 1. Color.white
    ) else (
      draw_texture_ex textures.to_s vector_curr 0. 1. Color.white
    )
  ) else (
    if gamevar.curr_chara_status = MOVING then (
      Vector2.set_x vector_curr ((Vector2.x vector_curr) -. ((taille_case_f)/.frames_speed_f) *. (float_of_int gamevar.curr_frame));
      
      match (gamevar.curr_frame mod 4) with 
      | 0 -> draw_texture_ex textures.to_w vector_curr 0. 1. Color.white
      | 1 -> draw_texture_ex textures.to_w_1 vector_curr 0. 1. Color.white
      | 2 -> draw_texture_ex textures.to_w_2 vector_curr 0. 1. Color.white
      | _ -> draw_texture_ex textures.to_w_3 vector_curr 0. 1. Color.white
    ) else (
      draw_texture_ex textures.to_w vector_curr 0. 1. Color.white
    )
  )

let draw_elements textures = 
  let open Raylib in

  let taille_case = Jeu.gameprop.taille_case in

  let curr_map = Jeu.get_current_map () in

  List.iter (fun el -> 
    let loc_x = el.loc.x * taille_case in
    let loc_y = el.loc.y * taille_case in

    let texture = get_texture el.e_type.name textures in
    
    draw_texture texture loc_x loc_y Color.white
  ) curr_map.elements_occ

let draw_outils textures =
  let open Raylib in

  let taille_case_f = float_of_int Jeu.gameprop.taille_case in

  List.iter (fun (pos, outil) ->
    let x = float_of_int pos.x *. taille_case_f in
    let y = float_of_int pos.y *. taille_case_f in
    let vector_tool = Vector2.create x y in
    let texture = match outil with
      | CANNE_A_PECHE -> textures.canne_a_peche
      | HACHE -> textures.hache
      | SCIE -> textures.scie
      | _ -> textures.unknown
    in
    draw_texture_ex texture vector_tool 0. 0.5 Color.white;
  ) !Jeu.outils_map

let get_action_menu_loc chara_pos ob_pos chara_dir =
  if chara_dir = EST || chara_dir = OUEST then (
    let new_y =
      if chara_pos.y <= (Jeu.gameprop.grille_height / 2) then 
        (chara_pos.y+1)
      else
        (chara_pos.y-1) in

    let new_x =
      if chara_pos.x < ob_pos.x then chara_pos.x
      else ob_pos.x in

    { x = new_x; y = new_y }

  ) else (
    let new_x =
      if chara_pos.x <= (Jeu.gameprop.grille_width / 2) then 
        (chara_pos.x+1)
      else
        (chara_pos.x-1) in

    let new_y =
      if chara_pos.y < ob_pos.y then chara_pos.y
      else ob_pos.y in

    { x = new_x; y = new_y }
  )

let draw_action_menu () =
  let open Raylib in
  let open Jeu in
  let open Util in

  let menu_data = 
    match gamevar.curr_menu_action with
    | Some action -> action
    | None -> failwith "Pas de menu enregistré" in

  let chara_pos = gamevar.curr_pos in
  let ob_pos = menu_data.linked_element.loc in
  let chara_dir = gamevar.curr_dir in

  let menu_pos = get_action_menu_loc chara_pos ob_pos chara_dir in

  let taille_case_f = f_of_i gameprop.taille_case in

  let rect_bg = 
    Rectangle.create 
      ((f_of_i menu_pos.x) *. taille_case_f) ((f_of_i menu_pos.y) *. taille_case_f)
      (taille_case_f *. 2.) taille_case_f in

  draw_rectangle_rounded rect_bg 0.5 0 (Color.create 0 0 0 80);

  let actions_list = menu_data.linked_element.e_type.actions in

  let actions_len = List.length actions_list in

  let curr_idx = menu_data.curr_idx in
 
  let t_case = gameprop.taille_case in

  List.iteri (fun i ac ->
    let txt = ac.a_name_displayed in

    let color = if i = curr_idx then Color.white else (Color.create 180 175 154 255) in

    draw_text 
      txt 
      (menu_pos.x * t_case + (t_case / 100)*30)
      (menu_pos.y * t_case + (t_case / 100)*10 + i*30*(t_case / 100))
      ((t_case / 100) * 22)
      color

  ) menu_data.linked_element.e_type.actions

let draw_action_description () =
  let open Raylib in
  let open Jeu in
  let open Util in

  let exc = 
    match gamevar.curr_action_executed with
    | Some e -> e
    | None -> failwith "Pas d'action enregistré" in

  let rect_bg = 
    Rectangle.create 
      ((f_of_i gameprop.screen_width) *. 0.33) ((f_of_i gameprop.screen_height) *. 0.45)
      ((f_of_i gameprop.screen_width) *. 0.33) ((f_of_i gameprop.screen_height) *. 0.10) in

  draw_rectangle_rounded rect_bg 0.5 0 (Color.create 0 0 0 80);

  let txt = exc.action.action_description ^ " " ^ exc.element.e_name_displayed ^ "." in

  draw_text 
      txt 
      (i_of_f ((f_of_i gameprop.screen_width) *. 0.35))
      (i_of_f ((f_of_i gameprop.screen_height) *. 0.48))
      (i_of_f ((f_of_i gameprop.screen_height) *. 0.04))
      Color.white 
      
let draw_catched_species textures =
  let open Raylib in
  let open Jeu in
  let open Util in

  let species = 
    match gamevar.curr_catched_species with
    | Some e -> e
    | None -> failwith "Pas d'action enregistré" in

  if (List.length species) = 0 then ()
  else
    let section_height = (f_of_i gameprop.screen_height) *. 0.15 in

    let rect_bg_width = (f_of_i gameprop.screen_width) *. 0.3 in
    let rect_bg_height = section_height *. (f_of_i (2 + (List.length species))) in

    let rect_bg_x = ((f_of_i gameprop.screen_width) *. 0.35)  in
    let rect_bg_y = ((f_of_i gameprop.screen_height) -. rect_bg_height) /. 2.0  in

    let rect_bg = 
      Rectangle.create rect_bg_x rect_bg_y rect_bg_width rect_bg_height in

    draw_rectangle_rounded rect_bg 0.2 0 (Color.create 0 0 0 80);

    let top_txt = "Vous avez trouvé de nouveaux\n\nspécimens d'espèces" in

    draw_text 
      top_txt
      (i_of_f ((f_of_i gameprop.screen_width) *. 0.371))
      (i_of_f (rect_bg_y +. (f_of_i gameprop.screen_width) *. 0.025))
      20
      Color.white;

    (* Section des espèces *)

    List.iteri (fun i sp -> 
      let section_y = rect_bg_y +. (section_height *. (1. +. (f_of_i i))) in

      let img = get_texture ("sp_" ^ (string_of_int sp.static.s_id)) textures in

      let img_x = rect_bg_x +. (rect_bg_width *. 0.05) in
      let img_y = section_y +. section_height *. 0.1 in

      let img_pos = Vector2.create img_x img_y in

      draw_texture_ex
        img img_pos 0.
        (get_texture_scale (section_height *. 0.9) img)
        Color.white;

      let sp_text_1 = "Spécimen n°" ^ (string_of_int i) in

      draw_text 
        sp_text_1 
        (i_of_f (rect_bg_x +. rect_bg_width *. 0.4))
        (i_of_f (section_y +. (section_height *. 0.18)))
        18
        Color.gold;

      let sp_text_2 = "(Allez dans le labo pour" in

      draw_text 
        sp_text_2
        (i_of_f (rect_bg_x +. rect_bg_width *. 0.4))
        (i_of_f (section_y +. 0.45 *. section_height))
        16
        Color.white;

      let sp_text_3 = 
        if sp.discovered = false || sp.given_name == "" then 
          "la nommer et/ou l'analyser)"
        else "la nommer et/ou l'analyser)" in
      
      draw_text 
        sp_text_3
        (i_of_f (rect_bg_x +. rect_bg_width *. 0.4))
        (i_of_f (section_y +.  0.65 *. section_height))
        16
        Color.white
      

    ) species;

    (* Section des boutons *)

    let txt_buttons = "(Entrée) pour fermer le menu\n\n(L) pour accéder au labo" in

    let tb_y = match (List.length species) with
              | 1 -> (i_of_f (rect_bg_y +. (rect_bg_height *. 0.75)))
              | 2 -> (i_of_f (rect_bg_y +. (rect_bg_height *. 0.80)))
              | _ -> (i_of_f (rect_bg_y +. (rect_bg_height *. 0.85))) in

    draw_text 
        txt_buttons
        (i_of_f (rect_bg_x +. rect_bg_width *. 0.15))
        tb_y
        18
        Color.gold


let draw_commandes () =
  let open Raylib in
  let open Jeu in
  let open Util in

  let txt = "Commandes :\n\nR : ramasser un outil\n\nE : ouvrir le menu d'actions" ^
            "\n\nL : entrer dans le labo\n\nEntrer : valider une action" ^
            "\n\nFlèches : se déplacer/\n\t\tnaviger dans le menu" in

  draw_text 
    txt 
    (i_of_f ((f_of_i gameprop.screen_width) *. 0.80))
    (i_of_f ((f_of_i gameprop.screen_height) *. 0.04))
    (i_of_f ((f_of_i gameprop.screen_height) *. 0.025))
    (Color.create 240 240 240 140)

let draw_game textures = 
  let map = Jeu.get_current_map () in
  let bg_color = map.background_color in

  Raylib.clear_background bg_color;

  (* -- Cases *)

  (* draw_cases bg_color; *)

  (* -- Obstacles *)

  draw_elements textures;

  (* -- Personnage *)

  draw_personnage textures;

  (* -- Affichage des outils sur la grille *)
  
  (* draw_outils textures; *)

  (* -- Afficher l'inventaire *)
  (* draw_inventaire textures Jeu.gamevar; *)

  (* -- Affichage du menu d'action si beosin  *)
  if Jeu.gamevar.curr_menu_action <> None then
    draw_action_menu ();

  if Jeu.gamevar.curr_action_executed <> None then
    draw_action_description ();

    (* -- Affichage du menu des espèces si beosin  *)
  if Jeu.gamevar.curr_catched_species <> None then
    draw_catched_species textures;

  draw_commandes ()

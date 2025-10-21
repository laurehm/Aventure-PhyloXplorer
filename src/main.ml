[@@@ocaml.warning "-26"]

open Jeu
open Graphic
open Types
open Json
open Util
open Graphic_labo 
open Raylib


type mode_jeu = Exploration | Labo
let mode_actuel = ref Exploration

let labo_player_pos   = ref (Vector2.create 300.0 300.0)
let labo_player_speed = 400.0  

let zone_listes   = Rectangle.create 100.0 100.0  125.0 200.0
let zone_non_obs  = Rectangle.create 500.0 500.0 750.0 200.0
let zone_en_cours = Rectangle.create 1100.0 50.0 175.0 250.0
let zone_arbre_phylo = Rectangle.create 480.0 210.0 350.0 220.0

let open_liste     = ref false
let open_non_obs   = ref false
let open_en_cours  = ref false
let open_arbre_phylo = ref false

let update_labo_player dt =
  let dir = ref (Vector2.create 0.0 0.0) in
  if is_key_down Key.Right then dir := Vector2.add !dir (Vector2.create 1.0 0.0);
  if is_key_down Key.Left  then dir := Vector2.add !dir (Vector2.create (-1.0) 0.0);
  if is_key_down Key.Up    then dir := Vector2.add !dir (Vector2.create 0.0 (-1.0));
  if is_key_down Key.Down  then dir := Vector2.add !dir (Vector2.create 0.0 1.0);
  if Vector2.length !dir > 0.0 then
    let dn = Vector2.normalize !dir in
    labo_player_pos := Vector2.add !labo_player_pos (Vector2.scale dn (labo_player_speed *. dt))

let setup () =
  let last_save = charger_player_save () in

  gamevar.curr_map <- last_save.current_map_id;
  gamevar.curr_pos <- last_save.current_position;
  gamevar.curr_dir <- last_save.current_direction;

  Raylib.init_window gameprop.screen_width gameprop.screen_height "Aventure PhyloXplorer";
  Raylib.set_target_fps gameprop.fps;

  get_all_textures ()

let rec loop textures =
  if Raylib.window_should_close () then (
    unload_textures textures;
    Raylib.close_window ()
  )
  else begin
    begin_drawing ();
    clear_background Color.raywhite;
    
    

    (match !mode_actuel with
    | Exploration ->
      if Raylib.is_key_pressed Raylib.Key.L then(
        mode_actuel := Labo;
        labo_player_pos := Vector2.create 650.0 100.0;
        Raygui.set_style
          (Raygui.Control.Default `Text_size)
          24;
      );
      let open Raylib in

      let w_duration = gameprop.walk_duration in

      if gamevar.curr_chara_status = FREEZED then (
        match gamevar.curr_menu_action with
        | Some menu -> 
            let acs_list = menu.linked_element.e_type.actions in

            if is_key_pressed Key.Up then 
              if menu.curr_idx > 0 then
                menu.curr_idx <- menu.curr_idx - 1;

            if is_key_pressed Key.Down then
              if menu.curr_idx < (List.length acs_list - 1) then
                menu.curr_idx <- menu.curr_idx + 1;

            if is_key_pressed Key.E then
              end_action gamevar;

            if is_key_pressed Key.Enter then
              execute_action gamevar (List.nth acs_list menu.curr_idx) menu.linked_element.e_type
      
        | None -> ()
      ) else if gamevar.curr_chara_status = DOING_ACTION then (

        gamevar.left_to_action <- gamevar.left_to_action -1;

      (* if gamevar.left_to_action = 0 then end_action gamevar *)
      if gamevar.left_to_action = 0 then find_species gamevar gamecon
    
    ) else if gamevar.curr_chara_status = SHOW_SPECIES then (
      if is_key_pressed Key.Enter then
        end_show_species gamevar
    
      ) else (

        if gamevar.curr_chara_status = MOVING then (
      
          gamevar.left_to_walk <- gamevar.left_to_walk -1;

          if gamevar.left_to_walk > 0 then (
            gamevar.curr_frame <- 
              ((i_of_f (
                (f_of_i (w_duration - gamevar.left_to_walk) /. f_of_i w_duration)
                  *. f_of_i gameprop.frames_speed)) + 1);
          ) else (
            (* si le personnage a fini son déplacement d'une case, on actualise sa
                position actuelle puis on regarde s'il en a un autre de prévu ou non *)

            if gamevar.target_pos <> None then
              gamevar.curr_pos <- Option.get gamevar.target_pos;

            gamevar.target_pos <- None;
            gamevar.curr_frame <- 1;

            match gamevar.next_dir with
            | Some dir -> move dir
            | None -> 
              gamevar.curr_chara_status <- STANDING;
              sauvegarder_player_save
                { current_map_id = gamevar.curr_map; current_position = gamevar.curr_pos;
                  current_direction = gamevar.curr_dir; }                
          )

        );

        (* Récupération des events *)

        if is_key_down Key.Up then (
          if gamevar.curr_chara_status <> MOVING then move NORD
          else (
            if gamevar.curr_dir <> NORD || gamevar.left_to_walk < (w_duration / 2) then
              gamevar.next_dir <- Some NORD
          )
        )
        else if is_key_down Key.Right then (
          if gamevar.curr_chara_status <> MOVING then move EST
          else (
            if gamevar.curr_dir <> EST || gamevar.left_to_walk < (w_duration / 2) then
              gamevar.next_dir <- Some EST
          )
        )
        else if is_key_down Key.Down then (
          if gamevar.curr_chara_status <> MOVING then move SUD
          else (
            if gamevar.curr_dir <> SUD || gamevar.left_to_walk < (w_duration / 2) then
              gamevar.next_dir <- Some SUD
          )
        )
        else if is_key_down Key.Left then (
          if gamevar.curr_chara_status <> MOVING then move OUEST
          else (
            if gamevar.curr_dir <> OUEST || gamevar.left_to_walk < (w_duration / 2) then
              gamevar.next_dir <- Some OUEST
          )
        );
      
        (* -- Ramasser Outil *)
        if is_key_pressed Key.R then
          ramasser_outil gamevar;
        
        if is_key_pressed Key.E then
          begin_action gamevar;

      );

      draw_game textures;

    



    
    | Labo ->
      let dt = get_frame_time () in

      let p_old = !labo_player_pos in
      update_labo_player dt;

      let p_new = !labo_player_pos in
      labo_player_pos := delimiter_position p_old p_new;

      let zone_sortie_labo = Rectangle.create 600.0 0.0 145.0 70.0 in 

      let p = !labo_player_pos in
      if check_collision_point_rec p zone_sortie_labo then
        mode_actuel := Exploration;

      dessiner_labo textures;

      let p = !labo_player_pos in
      draw_texture
        textures.point
        (Int.of_float (Vector2.x p) - 50)
        (Int.of_float (Vector2.y p) - 50)
        Color.white;

      let in_zone z = check_collision_point_rec !labo_player_pos z in

      let draw_hint_when z =
        if in_zone z then
          let x = Int.of_float (Vector2.x !labo_player_pos) - 40 in
          let y = Int.of_float (Vector2.y !labo_player_pos) - 40 in
          draw_text "Appuie sur =" x y 20 Color.yellow
      in
      draw_hint_when zone_listes;
      draw_hint_when zone_non_obs;
      draw_hint_when zone_en_cours;
      draw_hint_when zone_arbre_phylo;

      if is_key_pressed Key.Equal then begin
        if in_zone zone_listes   then open_liste    := not !open_liste;
        if in_zone zone_non_obs  then open_non_obs  := not !open_non_obs;
        if in_zone zone_en_cours then open_en_cours := not !open_en_cours;
        if in_zone zone_arbre_phylo then open_arbre_phylo := not !open_arbre_phylo;
      end;

      if !open_arbre_phylo then afficher_arbre_phylo 75;
      if !open_liste    then dessiner_liste_espece ();
      if !open_non_obs  then dessiner_individus_non_observer ();
      if !open_en_cours then dessiner_individus_en_observation ());
    
    end_drawing ();
    loop textures;
  end
    

let () = setup () |> loop

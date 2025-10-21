open Types
open Json

(* Initialisation de la grille et des variables du jeu *)

let () = Random.self_init ();;

let gameprop = charger_game_proprieties ()

let actions_tmp = ref (charger_actions ())

let characteristics_tmp = ref (charger_characteristics ())

let species_tmp = ref (charger_species !characteristics_tmp)

let player_species_loaded = charger_player_species !species_tmp
let player_species_tmp =
  if List.length player_species_loaded = 0 then
    ref (Util.init_player_species !species_tmp)
  else
    ref player_species_loaded

(* let player_species_tmp = ref (charger_player_species !species_tmp) *)

let map_elements_tmp = ref (charger_map_elements !actions_tmp)

let gamecon = {
  maps = List.init gameprop.map_count (fun i -> charger_map (i + 1) !map_elements_tmp !actions_tmp);
  actions = !actions_tmp;
  characteristics = !characteristics_tmp;
  player_species = !player_species_tmp;
}

let gamevar = {
  grille = Array.init gameprop.grille_width (fun _ -> Array.make gameprop.grille_height 0);
  curr_pos = { x = 0; y = 0 };
  target_pos = None;
  curr_dir = EST;
  next_dir = None;
  curr_frame = 1; (* la 1e frame d'un déplacement est la 1, celle de fin est 0 *)
  curr_chara_status = STANDING;
  left_to_walk = 0;
  curr_map = 1;
  curr_menu_action = None;
  curr_action_executed = None;
  curr_catched_species = None;
  left_to_action = 0;
  sac = charger_sac ();
  catching_history = charger_catching_history ()
}

let outils_map = ref (charger_outils ())

let get_current_map () =
  List.nth gamecon.maps (gamevar.curr_map - 1)

let change_map gv exit_location =
  gv.curr_map <- exit_location.to_map_id;
  gv.curr_pos <- exit_location.to_case

let get_maching_exit_location () =
  let curr_case = { x = gamevar.curr_pos.x; y = gamevar.curr_pos.y } in
  List.find_opt (fun el -> 
    el.direction = gamevar.curr_dir && el.from_case = curr_case 
  ) (get_current_map ()).exit_locations

let is_in_bounds direction =
  let x = gamevar.curr_pos.x in
  let y = gamevar.curr_pos.y in
  match direction with 
  | NORD -> y - 1 >= 0
  | EST -> x + 1 < gameprop.grille_width
  | SUD -> y + 1 < gameprop.grille_height
  | OUEST -> x - 1 >= 0


let is_no_obstacle x y =
  not (List.exists (fun el -> (not el.e_type.can_be_cross) && el.loc.x = x && el.loc.y = y) (get_current_map ()).elements_occ)

(* pour commencer un mouvement *)
let move direction = 
  let do_not_move () =
    if gamevar.curr_chara_status <> STANDING then
      gamevar.curr_chara_status <- STANDING;
      sauvegarder_player_save 
        { current_map_id = gamevar.curr_map; current_position = gamevar.curr_pos;
          current_direction = gamevar.curr_dir; } in

  let x = gamevar.curr_pos.x in
  let y = gamevar.curr_pos.y in

  gamevar.curr_dir <- direction;
  gamevar.next_dir <- None;

  (* pour voir s'il l'on sort vers une autre partie de la map ou non *)
  match get_maching_exit_location () with
    | Some el ->
        change_map gamevar el
    | None ->
        match direction with 
        | NORD ->
            if is_in_bounds NORD && is_no_obstacle x (y-1) then (
              gamevar.target_pos <- Some {x = gamevar.curr_pos.x; y = (gamevar.curr_pos.y -1)};
              gamevar.curr_chara_status <- MOVING;
              gamevar.left_to_walk <- gameprop.walk_duration
            ) else (
              do_not_move ()
            )
        | EST ->
            if is_in_bounds EST && is_no_obstacle (x+1) y then (
              gamevar.target_pos <- Some {x = (gamevar.curr_pos.x +1); y = gamevar.curr_pos.y};
              gamevar.curr_chara_status <- MOVING;
              gamevar.left_to_walk <- gameprop.walk_duration
            ) else (
              do_not_move ()
            )
        | SUD ->
            if is_in_bounds SUD && is_no_obstacle x (y+1) then (
              gamevar.target_pos <- Some {x = gamevar.curr_pos.x; y = (gamevar.curr_pos.y +1)};
              gamevar.curr_chara_status <- MOVING;
              gamevar.left_to_walk <- gameprop.walk_duration
            ) else (
              do_not_move ()
            )
        | OUEST ->
            if is_in_bounds OUEST && is_no_obstacle (x-1) y then (
              gamevar.target_pos <- Some {x = (gamevar.curr_pos.x -1); y = gamevar.curr_pos.y};
              gamevar.curr_chara_status <- MOVING;
              gamevar.left_to_walk <- gameprop.walk_duration
            ) else (
              do_not_move ()
            )
  

let ramasser_outil gv =
  let pos = gv.curr_pos in
  match List.partition (fun (o_pos, _) -> o_pos.x = pos.x && o_pos.y = pos.y) !outils_map with
  | ([], _) -> print_endline "Aucun outil ici !"
  | ([(_, outil)], reste) ->
      let existe = List.exists (fun (o, _) -> o = outil) gv.sac in
      if existe then
        gv.sac <- List.map (fun (o, q) -> if o = outil then (o, q + 1) else (o, q)) gv.sac
      else
        gv.sac <- (outil, 1) :: gv.sac;
      outils_map := reste;
      print_endline ("Tu as ramassé un " ^ outil_to_string outil ^ " !");

      sauvegarder_sac gv.sac;
  | _ -> ()

let begin_action gv = 
  let pos = gv.curr_pos in
  let dir = gv.curr_dir in
  let map = get_current_map () in

  let ob = ref None in

  if is_in_bounds dir then (
    List.iter (fun el ->
      match dir with
      | NORD ->
        if pos.x = el.loc.x && (pos.y-1) = el.loc.y then 
          ob := Some el
      | EST ->
        if (pos.x+1) = el.loc.x && pos.y = el.loc.y then 
          ob := Some el
      | SUD ->
        if pos.x = el.loc.x && (pos.y+1) = el.loc.y then 
          ob := Some el
      | OUEST ->
        if (pos.x-1) = el.loc.x && pos.y = el.loc.y then 
          ob := Some el
    ) map.elements_occ;

    match !ob with 
    | Some x -> 
      if List.length x.e_type.actions > 0 then (
        gv.curr_menu_action <- Some { linked_element = x; curr_idx = 0 };
        gv.curr_chara_status <- FREEZED
      );
    | None -> ()
  )
  
let end_action gv =
  gv.curr_menu_action <- None;
  gv.curr_action_executed <- None;
  gv.curr_chara_status <- STANDING

let execute_action gv action element =
  gv.curr_menu_action <- None;
  gv.curr_chara_status <- DOING_ACTION;
  gv.curr_action_executed <- Some { action; element };
  gv.left_to_action <- int_of_float (1.75 *. (float_of_int gameprop.fps))

(* à modifier (trop simple) *)
let choose_random_species gc =
  let total = List.length gc.player_species in
  let species_list = ref [] in 
  
  for _ = 1 to 3 do
    let idx = Random.int (total) in
    let sp = List.nth gc.player_species idx in
    
    let ratio = Random.float 1.0 in
    
    if sp.static.presence_rate <= ratio then
      species_list := sp :: !species_list
  done;
  
  !species_list

let set_all_physical_characteristics_as_discovered sp =
  List.iter (fun sc ->
    (* On cherche la characteristic complète correspondante *)
    match List.find_opt (fun c -> c.id = sc.chara_id) sp.static.characteristics with
    | Some full_c when full_c.category = PHYSICAL ->
        sc.discovered <- true
    | _ -> ()
  ) sp.characteristics

let update_new_species found =
  List.iter (fun f ->
    let sp = List.find (fun el -> 
      el.static.s_id = f.static.s_id
    ) gamecon.player_species in

    if not sp.discovered then (
      sp.discovered <- true;
      set_all_physical_characteristics_as_discovered sp
    )
  ) found;

  sauvegarder_player_species gamecon.player_species

let update_catching_history found =
  List.iter (fun el ->
    let entry = {
      ch_id = List.length gamevar.catching_history;
      species_id = el.static.s_id;
      date = "XXXX-XX-XX"; (* TODO *)
      current_age = 0; (* TODO *)
      is_alive = true;
    } in

    (* ajoute en début de liste *)
    gamevar.catching_history <- entry :: gamevar.catching_history
  ) found;

  sauvegarder_catching_history gamevar.catching_history

let start_show_species gv found =
    (* on fini l'action d'abord *)
    gv.curr_menu_action <- None;
    gv.curr_action_executed <- None;
    (* puis on commence à montrer les espèces attrapées *)
    gv.curr_catched_species <- Some found;
    gv.curr_chara_status <- SHOW_SPECIES

let end_show_species gv =
  (match gv.curr_catched_species with
   | Some s -> update_new_species s
   | None -> ());
  gv.curr_catched_species <- None;
  gv.curr_chara_status <- MOVING

(* temporaire *)
let print_catching sp =
  print_endline "----- Nouveau specimen capturé -----";
  Printf.printf "n° : %d\n" sp.ch_id;
  Printf.printf "espèce n° : %d\n" sp.species_id;
  Printf.printf "Date: %s\n" sp.date;
  Printf.printf "Age: %d\n" sp.current_age;
  Printf.printf "Vivant: %b" sp.is_alive;
  print_endline " "

(* à finir *)
(* parraléliser ? *)
let find_species gv gc (* action element *) =
  let found = choose_random_species gc in
  
  if (List.length found) > 0 then (
    start_show_species gv found;
    update_catching_history found
  ) else (
    end_action gv
  )

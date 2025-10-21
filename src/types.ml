type outil = 
  | HACHE
  | SCIE
  | CANNE_A_PECHE
  | AXE
  | SAW
  | MAGNIFING_GLASS

type type_obstacle = 
  | ARBRE
  | BUISSON
  | FLAQUE
  | FLEURS
  | MER

type direction = 
  | NORD
  | EST
  | SUD
  | OUEST

type chara_status = 
| STANDING
| MOVING
| FREEZED (* quand un menu est ouvert par ex. *)
| DOING_ACTION
| SHOW_SPECIES

type case = {
  x : int;
  y : int;
}

type action = {
  code : string;
  a_name_displayed : string;
  action_description : string;
}

(* type d'élément trouvable sur la map *)
type map_element = {
  name : string;
  e_name_displayed : string;
  actions : action list;
  tools : outil list;
  image_path : string;
  can_be_cross : bool;
}

(* occurence d'un élément *)
type element_occ = {
  e_type : map_element;
  loc : case;
}

type exit_location = {
  to_map_id : int;
  direction : direction;
  from_case : case;
  to_case : case;
}

type map = {
  id : int;
  width : int;
  height : int;
  background_color : Raylib.Color.t;
  elements_occ : element_occ list;
  exit_locations : exit_location list;
}

type menu_action = {
  linked_element : element_occ;
  mutable curr_idx : int;
}

type action_executed = {
  action : action;
  element : map_element;
}

type inventaire = (outil * int) list

type game_proprieties = {
  map_count : int;
  screen_width: int;
  screen_height: int;
  grille_width: int;
  grille_height: int;
  taille_case: int;
  fps: int;
  speed_modifier: float; (* temps de déplacement par rapport à 1s (ex: 0.5 -> 0,5s) *)
  frames_speed: int; (* nombre de sprites dans chaque déplacement une case *)
  walk_duration: int;
}

type obstacle = {
  otype : type_obstacle;
  pos : case;
}

type player_save = {
  current_map_id : int;
  current_position : case;
  current_direction : direction;
}

type textures = {
  arbre : Raylib.Texture.t;
  buisson : Raylib.Texture.t;
  flaque : Raylib.Texture.t;
  fleurs : Raylib.Texture.t;
  grass : Raylib.Texture.t;
  mer : Raylib.Texture.t;
  leaves : Raylib.Texture.t;
  mud : Raylib.Texture.t;
  pebbles : Raylib.Texture.t;
  rock : Raylib.Texture.t;
  rushes : Raylib.Texture.t;
  trunk : Raylib.Texture.t;
  point : Raylib.Texture.t;
  to_n : Raylib.Texture.t;
  to_n_1 : Raylib.Texture.t;
  to_n_2 : Raylib.Texture.t;
  to_n_3 : Raylib.Texture.t;
  to_e : Raylib.Texture.t;
  to_e_1 : Raylib.Texture.t;
  to_e_2 : Raylib.Texture.t;
  to_e_3 : Raylib.Texture.t;
  to_s : Raylib.Texture.t;
  to_s_1 : Raylib.Texture.t;
  to_s_2 : Raylib.Texture.t;
  to_s_3 : Raylib.Texture.t;
  to_w : Raylib.Texture.t;
  to_w_1 : Raylib.Texture.t;
  to_w_2 : Raylib.Texture.t;
  to_w_3 : Raylib.Texture.t;
  hache : Raylib.Texture.t;
  scie : Raylib.Texture.t;
  canne_a_peche : Raylib.Texture.t;
  labo : Raylib.Texture.t;
  labo_f : Raylib.Texture.t;
  labo_w : Raylib.Texture.t;
  labo_ne : Raylib.Texture.t;
  labo_se : Raylib.Texture.t;
  labo_sw : Raylib.Texture.t;
  labo_nw : Raylib.Texture.t;
  labo_entrance : Raylib.Texture.t;
  arbre_interface : Raylib.Texture.t;
  observation_interface : Raylib.Texture.t;
  especes_enregistrees : Raylib.Texture.t;
  stocker_especes :Raylib.Texture.t;
  sp_1 : Raylib.Texture.t;
  sp_2 : Raylib.Texture.t;
  sp_3 : Raylib.Texture.t;
  sp_4 : Raylib.Texture.t;
  sp_5 : Raylib.Texture.t;
  sp_6 : Raylib.Texture.t;
  sp_7 : Raylib.Texture.t;
  sp_8 : Raylib.Texture.t;
  sp_9 : Raylib.Texture.t;
  sp_10 : Raylib.Texture.t;
  sp_11 : Raylib.Texture.t;
  sp_12 : Raylib.Texture.t;
  sp_13 : Raylib.Texture.t;
  sp_14 : Raylib.Texture.t;
  sp_15 : Raylib.Texture.t;
  unknown : Raylib.Texture.t;
}


type espece = {
  id : int;
  adn : string; 
  mutable nom : string option;
  mutable caracteristiques : string list;
  nombre : int;

}

type individu = {
  id : int;
  mutable observe : string;
}

type phylo_tree =
  | Feuille of espece
  | Noeud of phylo_tree * phylo_tree * float * string 

  


type characteristic_category = 
  | PHYSICAL
  | BIOLOGICAL
  | BEHAVIORAL

type characteristic = {
  category : characteristic_category;
  sub_category : string;
  id : string;
  desc : string;
}

type species_characteristics = {
  chara_id : string;
  mutable discovered : bool;
}

type species = {
  s_id : int;
  dna : string;
  characteristics : characteristic list;
  presence_rate : float;
}

type player_species = {
  static : species;
  mutable discovered : bool; 
  mutable given_name : string;
  characteristics : species_characteristics list;
}

type catching = {
  ch_id : int;
  species_id : int;
  date : string;
  current_age : int;
  is_alive : bool;
}

type game_content = {
  maps : map list;
  actions : action list;
  characteristics : characteristic list;
  player_species : player_species list;
}

type game_variables = {
  grille : int array array;
  mutable curr_pos : case;
  mutable target_pos : case option;
  mutable curr_dir : direction;
  mutable next_dir : direction option;
  mutable curr_frame : int;
  mutable curr_chara_status : chara_status;
  mutable left_to_walk : int;
  mutable curr_map : int;
  mutable curr_menu_action : menu_action option;
  mutable curr_action_executed : action_executed option;
  mutable curr_catched_species : player_species list option;
  mutable left_to_action : int;
  mutable sac : inventaire;
  mutable catching_history : catching list;
}
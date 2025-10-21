open Raylib
open Types
open Labo
open Raygui 
open Phylo
open Json

open Yojson.Basic
open Yojson.Basic.Util


let texture_cache : (int, Raylib.Texture.t) Hashtbl.t = Hashtbl.create 16

let get_texture_for_id id =
  try Hashtbl.find texture_cache id
  with Not_found ->
    (* si pas encore chargé, on construit le chemin et on charge *)
    let filename = Printf.sprintf "resources/species/%d.png" id in
    let tex = Raylib.load_texture filename in
    Hashtbl.add texture_cache id tex;
    tex

let rec take n l =
  match n, l with
  | 0, _ | _, [] -> []
  | n, x :: xs -> x :: take (n - 1) xs

let rec drop n l =
  match n, l with
  | 0, _ -> l
  | _, [] -> []
  | n, _ :: xs -> drop (n - 1) xs

let split_in_two s =
  let len = String.length s in
  let mid = len / 2 in
  let pos =
    try String.rindex_from s mid ' '
    with Not_found -> mid
  in
  let first  = String.sub s 0 pos in
  let second = String.sub s (if pos < len then pos + 1 else pos) (len - pos - 1) in
  first, second

let rec profondeur arbre =
  match arbre with
  | Feuille _ -> 1
  | Noeud (g, d, _,_) -> 1 + max (profondeur g) (profondeur d)

let rec largeur arbre =
  match arbre with
  | Feuille _ -> 1
  | Noeud (g, d, _,_) -> largeur g + largeur d




let rec nb_feuilles arbre =
  match arbre with
  | Feuille _ -> 1
  | Noeud (g, d, _,_) -> nb_feuilles g + nb_feuilles d

let selection_mode = ref false
let selected_species = ref []
let resultat_ancetre : string option ref = ref None
let noeud_ancetre_commun : phylo_tree option ref = ref None

let espacement_feuille_base = 80
let ecart_y_base          = 60
let rayon_base            = 20.0
let x_offset_base         = 650

let scale = 0.7

let espacement_feuille = int_of_float (float espacement_feuille_base *. scale)
let ecart_y            = int_of_float (float ecart_y_base          *. scale)
let rayon             = rayon_base *. scale
let x_offset           = int_of_float (float x_offset_base         *. scale)



let rec dessiner_arbre arbre  y feuille_index =
  match arbre with
  | Feuille e ->
    let x = x_offset + (!feuille_index * espacement_feuille) in
      incr feuille_index;
      draw_circle x y rayon Color.brown;
      let nom = Option.value ~default:"?" e.nom in
      let text_width = measure_text nom 12 in
      draw_text nom (x - text_width / 2) (y - 6) 6  Color.white;
      if !selection_mode then (
        let mouse = get_mouse_position () in
        let dx = float x -. Vector2.x mouse in
        let dy = float y -. Vector2.y mouse in
        let distance = sqrt (dx *. dx +. dy *. dy) in
        if is_mouse_button_pressed MouseButton.Left && distance < rayon then (
          if not (List.mem nom !selected_species) then (
            selected_species := !selected_species @ [nom];
          )
        )
      );
      if List.length !selected_species = 2 then (
        match !arbre_phylo with
        | None -> draw_text "Arbre Vide" 100 100 6 Color.red;
        | Some arbre ->
            let n1, n2 = List.nth !selected_species 0, List.nth !selected_species 1 in
            match chercher_espece arbre n1, chercher_espece arbre n2 with
            | Some e1, Some e2 ->
              (match ancetre_commun arbre e1 e2 with
              | Some n ->
                let existing =
                  match n with Noeud (_,_,_,h) -> h | Feuille _ -> ""
                in
                let new_hypo =
                  if existing <> "" then mix3 existing e1.adn e2.adn
                  else mix2 e1.adn e2.adn
                in
                let arbre' = annotate_once arbre n new_hypo in
                arbre_phylo := Some arbre';
       
                noeud_ancetre_commun := Some n;
                resultat_ancetre := Some new_hypo;
                sauvegarder_arbre_json arbre;
                selection_mode := false
              | None ->
                  noeud_ancetre_commun := None;
                  resultat_ancetre := Some "Pas d’ancêtre commun")
            | _ -> resultat_ancetre := Some "Espèce(s) non trouvée(s)" ;
                   selection_mode := false
      );
      x;

  | Noeud (g, d, dist,hypo) ->
      let y_suivant = y + ecart_y in
      let xg = dessiner_arbre g y_suivant feuille_index in
      let xd = dessiner_arbre d y_suivant feuille_index in
      let x_centre = (xg + xd) / 2 in

      draw_line x_centre y xg y_suivant Color.darkbrown;
      draw_line x_centre y xd y_suivant Color.darkbrown;
      let couleur =
        match !noeud_ancetre_commun with
        | Some n when n == arbre -> Color.red
        | _ -> Color.darkbrown
      in
      draw_circle x_centre y rayon couleur;

      let dist_str = Printf.sprintf "%.2f" dist in
      let text_width = measure_text dist_str 12 in
      if hypo <> "" then(
        let s1, s2 = split_in_two hypo in
        let text_width1 = measure_text s1 6 in
        let text_width2 = measure_text s2 6 in
        let x1 = x_centre - text_width1 / 2 in
        let x2 = x_centre - text_width2 / 2 in
        draw_text s1 x1 (y - 6) 5 Color.white;
        draw_text s2 x2 (y - 6 + 10) 5 Color.white;
        )
      else draw_text dist_str (x_centre - text_width / 2) (y - 6) 8 Color.white;
      x_centre



let afficher_arbre_phylo y =
  draw_rectangle 20 20 1260 660 (Raylib.fade Color.gray 0.8);
  match !arbre_phylo with
  | None -> draw_text "Arbre Vide" 100 100 6 Color.red;
  | Some arbre ->
      let open Raylib in
      let feuille_index = ref 0 in
      ignore (dessiner_arbre arbre y feuille_index) ;

      let btn_rect = Rectangle.create 490. 630. 310. 40. in
      draw_rectangle_rec btn_rect Color.lightgray ;
      draw_text "Trouver un ancêtre commun" 500 640 20 Color.black ;

      if is_mouse_button_pressed MouseButton.Left &&
         check_collision_point_rec (get_mouse_position ()) btn_rect
      then (
        selection_mode := true ;
        selected_species := [] ;
        resultat_ancetre := None
      ) ;
      if !selection_mode then
        draw_text "Seletionner deux espèces" 0 0 20 Color.red 
      




let scroll_index_1 = ref 0 
let scroll_index_2 = ref 0
let scroll_index_3 = ref 0

let max_visible = 4       (* Nombre d'espèces visibles à la fois *)


let dessiner_liste_espece () =
  draw_rectangle 0 0 700 500 Color.white;
  draw_text "Espèces enregistrées :" 5 0 20 Color.black;

   
  let total = List.length !especes_trouvees in

  let max_visible = 2 in

  let btn_w, btn_h = 30, 30 in
  let btn_x = 690 - btn_w - 10 in
  let btn_up_y = 5 in
  let btn_down_y = 100  in
  let rect_up    = Rectangle.create (float btn_x) (float btn_up_y) (float btn_w) (float btn_h) in
  let rect_down  = Rectangle.create (float btn_x) (float btn_down_y) (float btn_w) (float btn_h) in


  let souris = Raylib.get_mouse_position () in
  if  is_mouse_button_pressed MouseButton.Left then begin
  if Raylib.check_collision_point_rec souris rect_up then
    scroll_index_1 := max (!scroll_index_1 - 1) 0;
  if Raylib.check_collision_point_rec souris rect_down then
    scroll_index_1 := min (!scroll_index_1 + 1) (total - max_visible);
  end;
  

  draw_rectangle btn_x btn_up_y btn_w btn_h Color.darkgray;
  draw_text "^" (btn_x + 8) (btn_up_y + 5) 20 Color.white;
  draw_rectangle btn_x btn_down_y btn_w btn_h Color.darkgray;
  draw_text "v" (btn_x + 10) (btn_down_y + 5) 20 Color.white;

  let visibles = drop !scroll_index_1 !especes_trouvees |> fun l -> take (min max_visible (List.length l)) l in

  let souris = Raylib.get_mouse_position () in

  let espace = 220 in

  List.iteri (fun i (espece : espece) ->
    let base_y = 15 + i * espace in
    let carte_x = 0 in
    let carte_y = base_y in
    let carte_width = 380 in
    let carte_height = 45 in
  
    let tex = get_texture_for_id espece.id in

    (* draw_texture tex  (carte_x + 10) (carte_y ) Raylib.Color.raywhite;   *)
    draw_texture_ex tex 
      (Vector2.create (float_of_int (carte_x + 10)) (float_of_int (carte_y)))
      0. 0.4 Raylib.Color.raywhite;  
    let nom = Option.value ~default:"Nom non défini" espece.nom in
    let texte = Printf.sprintf "- %s (%s)" nom espece.adn in
    draw_text texte (carte_x + 10) (carte_y + 8) 10 Color.black;
    List.iteri (fun j caract ->
      draw_text
        caract
        (carte_x + 300)         
        (carte_y + 20 + j * 15) 
        12                      
        Raylib.Color.black
    ) espece.caracteristiques;
      
    if not (espece_dans_arbre espece !arbre_phylo) then begin
      (* Bouton "Ajouter" *)
      let bouton_width = 140 in
      let bouton_height = 20 in
      let bouton_x = carte_x + carte_width - bouton_width + 300 in
      let bouton_y = carte_y + carte_height - bouton_height + 100 in
  
      draw_rectangle bouton_x bouton_y bouton_width bouton_height Color.darkgreen;
  
      let bouton_texte = "Ajouter à l'arbre" in
      let tw = measure_text bouton_texte 16 in
      let tx = bouton_x + (bouton_width - tw) / 2 in
      let ty = bouton_y + 4 in
      draw_text bouton_texte tx ty 9 Color.white;
  
      if is_mouse_button_pressed MouseButton.Left &&
         Vector2.x souris >= float bouton_x && Vector2.x souris <= float (bouton_x + bouton_width) &&
        Vector2.y souris >= float bouton_y && Vector2.y souris <= float (bouton_y + bouton_height)
      then (
        Labo.ajouter_espece_upgma espece;
        scroll_index_1 := min !scroll_index_1 (max 0 (total - max_visible))
      )
    end;
  ) visibles



let dessiner_individus_non_observer () =
  draw_rectangle 950 350 800 400 (Color.white);
  draw_text "Individus découverts :" 950 350 15 Color.black;

  let individus = List.filter (fun e -> String.equal e.observe "false") !individus_trouvees in
  let total = List.length individus in

  
  let max_visible = 2 in

  let btn_w, btn_h = 30, 30 in
  let btn_x = 940 - btn_w - 10 in
  let btn_up_y = 475 in
  let btn_down_y =  max_visible * 60 + 465  in
  let rect_up    = Rectangle.create (float btn_x) (float btn_up_y) (float btn_w) (float btn_h) in
  let rect_down  = Rectangle.create (float btn_x) (float btn_down_y) (float btn_w) (float btn_h) in


  let souris = Raylib.get_mouse_position () in
  if  is_mouse_button_pressed MouseButton.Left then begin
  if Raylib.check_collision_point_rec souris rect_up then
    scroll_index_2 := max (!scroll_index_2 - 1) 0;
  if Raylib.check_collision_point_rec souris rect_down then
    scroll_index_2 := min (!scroll_index_2 + 1) (total - max_visible);
  end;

  
  draw_rectangle btn_x btn_up_y btn_w btn_h Color.darkgray;
  draw_text "^" (btn_x + 8) (btn_up_y + 5) 20 Color.white;
  draw_rectangle btn_x btn_down_y btn_w btn_h Color.darkgray;
  draw_text "v" (btn_x + 10) (btn_down_y + 5) 20 Color.white;


  let visibles = drop !scroll_index_2 individus |> fun l -> take (min max_visible (List.length l)) l in

  let souris = Raylib.get_mouse_position () in

  let espace = 160 in

  List.iteri (fun i (individu : individu) ->
    let base_y = 330 + i * espace in
    let carte_x = 950 in
    let carte_y = base_y in
    let carte_width = 380 in
    let carte_height = 55 in
  
    draw_rectangle (carte_x + 15) (carte_y + 40) carte_width carte_height (Raylib.fade Color.darkgray 0.3);
    let tex = get_texture_for_id individu.id in

    (* draw_texture tex  (carte_x + 10) (carte_y + 8) Raylib.Color.raywhite;   *)
    draw_texture_ex tex 
      (Vector2.create (float_of_int (carte_x + 10)) (float_of_int (carte_y + 8)))
      0. 0.4 Raylib.Color.raywhite;  
    (* Bouton "Observer" *)
    let bouton_width = 140 in
    let bouton_height = 20 in
    let bouton_x = carte_x + carte_width - bouton_width - 10 in
    let bouton_y = carte_y + carte_height - bouton_height +100 in
  
    draw_rectangle bouton_x bouton_y bouton_width bouton_height Color.darkgreen;
  
    let bouton_texte = "Observer" in
    let tw = measure_text bouton_texte 16 in
    let tx = bouton_x + (bouton_width - tw) / 2 in
    let ty = bouton_y + 4 in
    draw_text bouton_texte tx ty 9 Color.white;
  
    if is_mouse_button_pressed MouseButton.Left &&
       Vector2.x souris >= float bouton_x && Vector2.x souris <= float (bouton_x + bouton_width) &&
       Vector2.y souris >= float bouton_y && Vector2.y souris <= float (bouton_y + bouton_height)
    then (
      individu.observe<-"en cours";
      sauvegarder_individus "resources/json/individus.json";
      sauvegarder_especes "resources/json/especes.json";
      scroll_index_2 := min !scroll_index_2 (max 0 (total - max_visible))
    )
  ) visibles



(* variables globales pour le formulaire *)
let formulaire_visible = ref false
let nom_espece         = ref ""
let editing_nom    = ref false


let selected_espece       = ref None 

let dessiner_individus_en_observation () =

  draw_rectangle 950 0 800 400 Color.white;
  draw_text "Individus en observation :" 950 5 12 Color.black;

  let individus =
    List.filter (fun e -> String.equal e.observe "en cours") !individus_trouvees
  in
  let total = List.length individus in
  let max_visible = 2 in

  let btn_w, btn_h = 30, 30 in
  let btn_x = 940 - btn_w - 10 in
  let btn_up_y = 5 in
  let btn_down_y =  max_visible * 60 -10  in
  let rect_up    = Rectangle.create (float btn_x) (float btn_up_y) (float btn_w) (float btn_h) in
  let rect_down  = Rectangle.create (float btn_x) (float btn_down_y) (float btn_w) (float btn_h) in


  let souris = Raylib.get_mouse_position () in
  if  is_mouse_button_pressed MouseButton.Left then begin
  if Raylib.check_collision_point_rec souris rect_up then
    scroll_index_3 := max (!scroll_index_2 - 1) 0;
  if Raylib.check_collision_point_rec souris rect_down then
    scroll_index_3 := min (!scroll_index_2 + 1) (total - max_visible);
  end;
  

    draw_rectangle btn_x btn_up_y btn_w btn_h Color.darkgray;
    draw_text "^" (btn_x + 8) (btn_up_y + 5) 20 Color.white;
    draw_rectangle btn_x btn_down_y btn_w btn_h Color.darkgray;
    draw_text "v" (btn_x + 10) (btn_down_y + 5) 20 Color.white;

  let visibles =
    individus
    |> drop !scroll_index_3
    |> fun l -> take (min max_visible (List.length l)) l
  in

  let resultat_message = ref None in 

  List.iteri (fun i (individu : individu)->
    let base_y =  i * 160 -20 in
    let carte_x, carte_y = 910, base_y in
    let carte_w, carte_h = 380, 45 in

    let tex = get_texture_for_id individu.id in

    (* draw_texture tex  (carte_x + 10) (carte_y + 8) Raylib.Color.raywhite;   *)
    draw_texture_ex tex 
      (Vector2.create (float_of_int (carte_x + 10)) (float_of_int (carte_y + 8)))
      0. 0.5 Raylib.Color.raywhite; 
    draw_rectangle (carte_x + 40) (carte_y + 60) carte_w carte_h (Raylib.fade Color.darkgray 0.3);
    

    let bw, bh = 140, 20 in
    let bx = carte_x + carte_w - bw - 10 in
    let by = carte_y + carte_h - bh + 100 in
    draw_rectangle bx by bw bh Color.darkgreen;
    let label = "Enregistrer" in
    let tw = measure_text label 16 in
    draw_text label (bx + (bw - tw) / 2) (by + 4) 9 Color.white;

    if is_mouse_button_pressed MouseButton.Left &&
      Vector2.x souris  >= float bx && Vector2.x souris  <= float (bx + bw) &&
      Vector2.y souris  >= float by && Vector2.y souris  <= float (by + bh)
    then (
      let exists_same_id =
        List.exists (fun (e : espece) ->  e.id = individu.id) !especes_trouvees
      in
      if exists_same_id then begin
        resultat_message := Some "Cette espèce est déjà enregistrée !";
        individu.observe<-"true";
        selected_espece:= None;
        sauvegarder_individus "resources/json/individus.json";
      end else begin
        (match ajouter_nouvelle_espece individu with
        | Ok nouvelle_espece ->
            Printf.printf "Espèce ajoutée : ADN = %s, nombre = %d\n"
            nouvelle_espece.adn nouvelle_espece.nombre
        | Error msg ->
          prerr_endline ("Erreur lors de l’ajout de l’espèce : " ^ msg));
        formulaire_visible := true;
        editing_nom := true;
        selected_espece := List.find_opt (fun (e: espece) -> e.id = individu.id) !especes_trouvees;
        scroll_index_3 := min !scroll_index_3 (max 0 (total - max_visible))
      end
    );
  ) visibles;
  (match !resultat_message with
  | Some msg ->
     draw_text msg 910 (200 - 20) 12 Color.red;
     resultat_message := None
  | None -> ());

  if !formulaire_visible then begin
    let fx, fy, fw, fh = 1020, 100, 460, 150 in
    draw_rectangle fx fy fw fh (Raylib.fade Color.black 0.7);
    draw_text "Entrez le nom de l'espèce :" (fx + 10) (fy + 10) 18 Color.white;
  
    let rect = Rectangle.create
      (float (fx + 10)) (float (fy + 40))
      (float (fw - 20)) 30.0
    in
    let new_txt, _ = text_box rect !nom_espece !editing_nom in
    nom_espece := new_txt;
  
    (* bouton Confirmer *)
    let cbx, cby, cbw, cbh = fx + 10, fy + 80, 150, 30 in
    draw_rectangle cbx cby cbw cbh Color.darkgreen;
    let label = "Confirmer" in
    let tw = measure_text label 20 in
    draw_text label (cbx + (cbw - tw)/2) (cby + 5) 20 Color.white;
  
    if is_mouse_button_pressed MouseButton.Left then
      let mx, my = Vector2.(x (get_mouse_position ()), y (get_mouse_position ())) in
      if mx >= float cbx && mx <= float (cbx + cbw)
      && my >= float cby && my <= float (cby + cbh)
      then begin
        (match !selected_espece with
        | Some espece ->
            espece.nom     <- Some !nom_espece;
            sauvegarder_especes "resources/json/especes.json"
        | None -> ());
        formulaire_visible := false;
        editing_nom       := false;
        nom_espece        := "";
        selected_espece   := None;
      end
  end





let obstacle_rects  = [
  Rectangle.create 510. 230. 290. 207.;
  Rectangle.create 0. 0. 150. 410. ;
  Rectangle.create 1130. 0. 160. 273.;
  Rectangle.create 900. 530. 380. 161. ;
  Rectangle.create 520. 530. 380. 161.;
]

let bord v minv maxv =
  if v < minv then minv
  else if v > maxv then maxv
  else v

let delimiter_position  old_pos new_pos =
  let x' = bord (Vector2.x new_pos)
                  40.
                  (1300.  -. 40.)
  and y' = bord (Vector2.y new_pos)
                  40.
                  (700. -. 40.)
  in
  let p_clamped = Vector2.create x' y' in
  if List.exists
       (fun rect -> check_collision_point_rec p_clamped rect)
       (obstacle_rects )
  then
    old_pos
  else
    p_clamped


  
let dessiner_labo textures =
  draw_texture textures.labo_f 0 0 Color.white;
  draw_texture textures.arbre_interface 530 250 Color.white;
  draw_texture textures.especes_enregistrees 0 0 Color.white;
  draw_texture textures.observation_interface 1150 0 Color.white;
  draw_texture textures.stocker_especes 920 550 Color.white;
  draw_texture textures.stocker_especes 540 550 Color.white;
  
  let dx = 600 and dy = 0 and dw = 140 and dh = 70 in
  draw_rectangle dx dy dw dh Color.darkgray;
  draw_rectangle_lines dx dy dw dh Color.gold;
  let handle_radius = 5. in
  let hx = dx + dw - 15 in        
  let hy = dy + dh / 2 in         
  draw_circle hx hy handle_radius Color.gold;
  
        let history =
          try from_file "resources/json/saves/catching_history.json" |> to_list
          with _ -> []
        in
      
        let new_ids =
          history
          |> List.map (fun js ->
               match js |> member "species_id" with
               | `Int n -> n
               | _ -> failwith "catching_history.json: species_id invalide"
             )
        in
      
        let nouveaux =
          List.map (fun sid -> { id = sid; observe = "false" }) new_ids
        in
      
        individus_trouvees := !individus_trouvees @ nouveaux;
      
        sauvegarder_individus "resources/json/individus.json";
      
        Yojson.Basic.to_file
          "resources/json/saves/catching_history.json"
          (`List []);

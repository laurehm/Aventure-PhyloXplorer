open Types


(* distance de Hamming entre deux ADN *)
let distance_hamming a b =
  if String.length a <> String.length b then
    failwith "ADN de longueurs différentes"
  else
    String.to_seqi a
    |> Seq.map (fun (i, c) -> if c <> b.[i] then 1 else 0)
    |> Seq.fold_left ( + ) 0
    |> float_of_int


module TreePair = struct
  type t = phylo_tree * phylo_tree
  let compare (a1, b1) (a2, b2) =
    let c1 = compare a1 a2 in
    if c1 <> 0 then c1 else compare b1 b2
end

module DistanceMap = Map.Make(TreePair)

let add_distance dmap a b dist =
  let key = if compare a b < 0 then (a, b) else (b, a) in
  DistanceMap.add key dist dmap

let find_distance dmap a b =
  let key = if compare a b < 0 then (a, b) else (b, a) in
  DistanceMap.find key dmap

let upgma (especes : espece list) : phylo_tree =
  let trees = List.map (fun e -> Feuille e) especes in

  (* Initialisation de la distance *)
  let init_distances =
    List.fold_left (fun acc t1 ->
      List.fold_left (fun acc t2 ->
        if t1 == t2 then acc
        else
          let e1 = match t1 with Feuille e -> e | _ -> failwith "Not a leaf" in
          let e2 = match t2 with Feuille e -> e | _ -> failwith "Not a leaf" in
          let d = distance_hamming e1.adn e2.adn in
          add_distance acc t1 t2 d
      ) acc trees
    ) DistanceMap.empty trees
  in

  let rec taille_arbre = function
    | Feuille _ -> 1
    | Noeud (g, d, _,_) -> taille_arbre g + taille_arbre d
  in

  let rec boucle arbres distances =
    match arbres with
    | [t] -> t
    | _ ->
      (* Trouver le couple le plus proche *)
      let pairs = 
        List.concat_map (fun a ->
          List.map (fun b -> (a, b)) arbres
        ) arbres
        |> List.filter (fun (a, b) -> a != b)
        |> List.map (fun (a, b) -> 
          let dist = find_distance distances a b in
          (a, b, dist)
        )
      in
      let (a, b, dist) = List.fold_left (fun (a1, b1, d1) (a2, b2, d2) ->
        if d2 < d1 then (a2, b2, d2) else (a1, b1, d1)
      ) (List.hd pairs) (List.tl pairs) in

      let new_tree = Noeud (a, b, dist /. 2.0,"") in

      (* Mettre à jour la distance *)
      let distances' =
        List.fold_left (fun acc t ->
          if t != a && t != b then
            let d1 = find_distance acc t a in
            let d2 = find_distance acc t b in
            let ta = float_of_int (taille_arbre a) in
            let tb = float_of_int (taille_arbre b) in
            let new_dist = (ta *. d1 +. tb *. d2) /. (ta +. tb) in
            add_distance acc t new_tree new_dist
          else acc
        ) distances arbres
        |> DistanceMap.filter (fun (x, y) _ -> x <> a && y <> a && x <> b && y <> b)
      in

      let new_forest = new_tree :: List.filter (fun t -> t != a && t != b) arbres in
      boucle new_forest distances'
  in

  boucle trees init_distances


let mix2 a b =
  let len = min (String.length a) (String.length b) in
  let buf = Buffer.create len in
  for i = 0 to len - 1 do
    Buffer.add_char buf (if a.[i] = b.[i] then a.[i] else '?')
  done;
  Buffer.contents buf


let mix3 a b c =
  let len = List.fold_left min (String.length a) [String.length b; String.length c] in
  let buf = Buffer.create len in
  for i = 0 to len - 1 do
    let ai = a.[i] and bi = b.[i] and ci = c.[i] in
    let ch =
      if ai <> '?' then
        ai
      else if bi = ci then
        bi
      else
        '?'
    in
    Buffer.add_char buf ch
  done;
  Buffer.contents buf

let rec annotate_once arbre cible new_hypo =
  match arbre with
  | Noeud (g, d, dist, hypo) ->
      if arbre == cible then
        Noeud (g, d, dist, new_hypo)
      else
        let g' = annotate_once g cible new_hypo in
        let d' = annotate_once d cible new_hypo in
        Noeud (g', d', dist, hypo)
  | Feuille _ ->
      arbre  

let rec ancetre_commun arbre espece1 espece2 =
  match arbre with
  | Feuille e -> 
      if e =espece1 || e= espece2 then Some (Feuille e)
      else None

  | Noeud (g, d, _, _) ->
      let gauche = ancetre_commun g espece1 espece2 in
      let droite = ancetre_commun d espece1 espece2 in
      match gauche, droite with

      | Some _, Some _ -> Some arbre

      | Some x, None -> Some x
      | None, Some y -> Some y
      | None, None   -> None



let rec chercher_espece arbre nom_cible =
  match arbre with
  | Feuille e -> (
      match e.nom with
      | Some n when n = nom_cible -> Some e
      | _ -> None
    )
  | Noeud (g, d, _,_) ->
      match chercher_espece g nom_cible with
      | Some e -> Some e
      | None -> chercher_espece d nom_cible


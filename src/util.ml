let f_of_i i = float_of_int i

let i_of_f f = int_of_float f

(* placer autre part ? *)
let init_player_species (static_species : Types.species list) : Types.player_species list =
  let open Types in

  List.map (fun sp ->
    {
      static = sp;
      discovered = false;
      given_name = "";
      characteristics =
        List.map (fun ch ->
          { chara_id = ch.id; discovered = false }
        ) sp.characteristics;
    }
  ) static_species
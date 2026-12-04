open! Core
open! Hardcaml
open! Signal

(* from janestreet:hardcaml/docs/single_port_ram.md *)
let single_port_ram ~clock ~address ~write_enable ~write_data =
  let spec = Reg_spec.create ~clock () in
  (multiport_memory
     (Int.pow 2 (width address))
     ~write_ports:
       [|
         {
           write_clock = clock;
           write_enable;
           write_address = address;
           write_data;
         };
       |]
     ~read_addresses:[| address |]).(0)
  |> reg spec

(** loads data from UART into single-port ram. in the "real world" this would be
    tailored to the data it's processing, but here the data widths are made up
    and the points don't matter. *)
module Loader = struct
  module I = struct
    type 'a t = {
      clock : 'a;
      clear : 'a;
      uart_rx : 'a;
          (* in the "real world" this would be an actual implementation, but we don't need it to be right now *)
      uart_rts : 'a; (* "ready to send" *)
    }
    [@@deriving hardcaml]
  end

  module O = struct
    type 'a t = {
      load_finished : 'a;
      (* FIXME "Unbound value Write_port.port_names_and_widths" *)
      ram_write_port : 'a Write_port.t;
      data_length : 'a; [@bits 12]
      uart_rx_ready : 'a;
    }
    [@@deriving hardcaml]
  end

  let create scope (i : _ I.t) : _ O.t =
    let spec = Reg_spec.create ~clock:i.clock ~clear:i.clear () in
    let counter = reg_fb spec ~width:13 ~f:(fun x -> x +:. 1) in
    let index = msbs counter in
    {
      load_finished = i.uart_rts;
      ram_write_port =
        {
          write_clock = i.clock;
          write_address = index;
          write_data = sel_bottom i.uart_rts 18;
          write_enable = vdd;
        };
      data_length = msbs counter;
      uart_rx_ready = vdd;
    }

  let hierarchical (scope : Scope.t) =
    let module Scoped = Hierarchy.In_scope (I) (O) in
    Scoped.hierarchical ~name:"loader" ~scope create
end

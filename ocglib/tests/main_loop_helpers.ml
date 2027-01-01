let run_until ?(timeout_ms = 10_000) start =
  let loop = Glib.Main.create false in
  let is_finished = Atomic.make false in
  let timeout =
    Glib.Timeout.add ~ms:timeout_ms
      ~callback:(fun () ->
        Glib.Main.quit loop;
        true)
      ()
  in
  let finish () =
    Atomic.set is_finished true;
    ignore
      (Glib.Idle.add (fun () ->
           Glib.Main.quit loop;
           false)
        : Glib.Idle.id)
  in
  start finish;
  Glib.Main.run loop;
  Glib.Timeout.remove timeout;
  Atomic.get is_finished

let allocate_for_a_while () =
  for _ = 1 to 200 do
    ignore (Sys.opaque_identity (List.init 5000 string_of_int))
  done

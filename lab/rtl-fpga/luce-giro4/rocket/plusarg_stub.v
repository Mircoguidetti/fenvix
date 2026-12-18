// Sostituto di plusarg_reader di rocket-chip (luce giro 4): l'uscita è sempre DEFAULT, nessun $value$plusargs.
// Serve solo a convertire il Verilog pubblicato da Parendi in FNX-IR per misurare il calendario (nessuna simulazione).
module plusarg_reader #(parameter FORMAT = "borked=%d", parameter integer WIDTH = 1,
                        parameter [WIDTH-1:0] DEFAULT = 0) (output [WIDTH-1:0] out);
  assign out = DEFAULT;
endmodule

// Chip di prova di G1 (revisore esterno del giro 10): `(* parallel_case, full_case *) case (1'b1)` senza tutti i casi.
// Lo standard (e il simulatore Verilator) con nessun caso vero tiene w = 0, il convertitore (CIRCT) prende l'ultimo caso come la
// sintesi, senza dirlo: lo deve prendere il confronto con Verilator a ingressi a caso, e genera.py si deve fermare.
module cp(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] w;
  always @* begin
    w = 8'h00;
    (* parallel_case, full_case *)
    case (1'b1)
      d[0]: w = 8'h11;
      d[1]: w = 8'h22;
    endcase
  end
  always @(posedge clk) q <= w;
endmodule

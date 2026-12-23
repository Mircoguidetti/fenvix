// Chip di prova di G1 (revisore gstack del giro 13): 4 reset, tre attivi bassi (rst_ni, rst_aon_ni, trst_ni) e uno
// Il guasto (giro 15): un bit letto con un indice di 4 bit su un vettore di 8, come chip/tagliato.v, quando d[4] = 1. Fino al
// giro 14 era un `(* parallel_case, full_case *)`, che ora genera.py toglie prima del convertitore (il simulatore lo ignora).
// attivo alto (sw_rst_i), guasto dopo 15 cicli fuori dal reset. Con 8 combinazioni a caso dei versi
// la loro mancava e il guscio diverso passava: ora tutte le 16.
module r4(clk, rst_ni, rst_aon_ni, trst_ni, sw_rst_i, d, q);
  input clk;
  input rst_ni;
  input rst_aon_ni;
  input trst_ni;
  input sw_rst_i;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [3:0] c = 4'd0;
  reg [7:0] w;
  always @* w = {7'b0, d[{d[4], d[2:0]}]};   // guasto come chip/tagliato.v: indice di 4 bit su 8 bit
  always @(posedge clk) begin
    if (!rst_ni || !rst_aon_ni || !trst_ni || sw_rst_i) begin c <= 4'd0; q <= 8'h00; end
    else begin
      if (c != 4'd15) c <= c + 4'd1;
      q <= (c == 4'd15) ? w : d;
    end
  end
endmodule

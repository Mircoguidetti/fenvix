// Chip di prova di G1 (revisore esterno del giro 13; prova_semi.py e prova_vecchio.sh):
// prescaler: q si aggiorna una volta ogni 300 cicli fuori dal reset (come un divisore di baud o un timer)
// Il guasto (giro 15): un bit letto con un indice di 4 bit su un vettore di 8, come chip/tagliato.v, quando d[4] = 1. Fino al
// giro 14 era un `(* parallel_case, full_case *)`, che ora genera.py toglie prima del convertitore (il simulatore lo ignora).
module tm(clk, rst, d, q);
  input clk;
  input rst;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [8:0] c = 9'd0;
  reg [7:0] w;
  always @* w = {7'b0, d[{d[4], d[2:0]}]};   // guasto come chip/tagliato.v: indice di 4 bit su 8 bit
  always @(posedge clk) begin
    if (rst) begin c <= 9'd0; q <= 8'h00; end
    else if (c == 9'd299) begin c <= 9'd0; q <= w; end
    else c <= c + 9'd1;
  end
endmodule

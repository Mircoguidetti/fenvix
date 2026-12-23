// Chip di prova di G1 (revisori del giro 12): come reset_ni.v, ma con il reset dei bus AXI `aresetn` (attivo basso,
// Il guasto (giro 15): un bit letto con un indice di 4 bit su un vettore di 8, come chip/tagliato.v, quando d[4] = 1. Fino al
// giro 14 era un `(* parallel_case, full_case *)`, che ora genera.py toglie prima del convertitore (il simulatore lo ignora).
// sincrono come negli IP AXI-Lite) e un secondo reset `sw_rst` attivo alto. Il confronto deve riconoscere tutti e due
// i nomi e provare le combinazioni dei versi: si deve fermare nella corsa "aresetn basso, sw_rst alto".
module ra(clk, aresetn, sw_rst, d, q);
  input clk;
  input aresetn;
  input sw_rst;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [3:0] c = 4'd0;
  reg [7:0] w;
  always @* w = {7'b0, d[{d[4], d[2:0]}]};   // guasto come chip/tagliato.v: indice di 4 bit su 8 bit
  always @(posedge clk) begin
    if (!aresetn || sw_rst) begin c <= 4'd0; q <= 8'h00; end
    else begin
      if (c != 4'd15) c <= c + 4'd1;
      q <= (c == 4'd15) ? w : d;
    end
  end
endmodule

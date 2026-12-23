// Chip di prova di G1 (revisori del giro 11): reset sincrono attivo basso chiamato `rst_ni` (stile lowRISC), un
// Il guasto (giro 15): un bit letto con un indice di 4 bit su un vettore di 8, come chip/tagliato.v, quando d[4] = 1. Fino al
// giro 14 era un `(* parallel_case, full_case *)`, che ora genera.py toglie prima del convertitore (il simulatore lo ignora).
// contatore che deve arrivare a 15 fuori dal reset, poi un guasto che il convertitore traduce diverso dal
// simulatore. Con tutti i bit a caso il chip esce dal reset per 15 cicli di fila quasi mai: il confronto lo deve
// prendere nella corsa con i reset attivi bassi (il verso non si indovina dal nome), e genera.py si deve fermare.
module rn(clk, rst_ni, d, q);
  input clk;
  input rst_ni;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [3:0] c = 4'd0;
  reg [7:0] w;
  always @* w = {7'b0, d[{d[4], d[2:0]}]};   // guasto come chip/tagliato.v: indice di 4 bit su 8 bit
  always @(posedge clk) begin
    if (!rst_ni) begin c <= 4'd0; q <= 8'h00; end
    else begin
      if (c != 4'd15) c <= c + 4'd1;
      q <= (c == 4'd15) ? w : d;
    end
  end
endmodule

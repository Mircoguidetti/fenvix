// Variante di chip/bl.v (revisore gstack del giro 7): l'uscita q è scritta dall'argomento `output` di una funzione
// chiamata nel blocco con il fronte, quindi cambia subito come con `=`. Il guscio la deve scrivere con `=`.
module bl(clk, q);
  input clk;
  output [7:0] q;
  logic [7:0] q = 8'h00;
  logic [7:0] s = 8'h00;
  function automatic void piu_uno(input logic [7:0] a, output logic [7:0] o);
    o = a + 8'd1;
  endfunction
  always @(posedge clk) begin
    piu_uno(s, q);
    s <= s + 8'd1;
  end
endmodule

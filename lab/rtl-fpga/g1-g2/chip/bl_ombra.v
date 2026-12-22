// Variante di chip/bl.v (revisori del giro 6): una variabile locale di un blocco con nome si chiama come la porta q ed
// è scritta con `=`; la porta q cambia con `<=`. Il guscio deve scrivere q con `<=` (le variabili si riconoscono per
// indirizzo nell'albero di Verilator, non per nome).
module bl(clk, q);
  input clk;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] s = 8'h00;
  always @(posedge clk) begin : b
    reg [7:0] q;
    q = s + 8'd2;
    s <= q;
  end
  always @(posedge clk) q <= q + 8'd1;
endmodule

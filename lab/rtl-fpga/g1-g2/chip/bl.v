// Chip di prova di G1, scritto da noi (revisore esterno del giro 5): il registro dell'uscita q cambia con `=` in un
// always con il fronte. Nel chip q cambia nella stessa parte del passo del fronte; chi usa q come clock (un'altra
// istanza, un `@(posedge q[0])` del banco) legge gli ingressi in quel punto. Il guscio deve scrivere q con `=` anche lui.
module bl(clk, q);
  input clk;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q = q + 8'd1;
endmodule

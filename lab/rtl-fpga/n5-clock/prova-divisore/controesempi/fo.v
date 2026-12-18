// Revisore esterno del codice, giro 2: registro scritto con `=` attraverso l'argomento output di una function void
// (nell'albero di Verilator VARREF WR sotto TASKREF/ARG, non sotto ASSIGN): accettato dalla versione del giro 1.
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0, r3 = 1'b0;
  function automatic void setv(output logic o, input logic i); o = i; endfunction
  always @(posedge clk) r1 <= a;
  always @(posedge clk) setv(r2, r1);
  always @(posedge clk) r3 <= r2;
  assign y_o = r3;
  assign r_o = r2;
endmodule

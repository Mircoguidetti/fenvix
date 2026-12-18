// Revisori del codice, giro 3: `++` dentro l'indice di un `<=`, con k usata solo nel suo blocco (c'era già prima di N5).
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0;
  reg [1:0] mm = 2'b0;
  reg k = 1'b0;
  always @(posedge clk) r1 <= a;
  always @(posedge clk) mm[k++] <= a ^ r1;
  assign y_o = mm[0];
  assign r_o = mm[1];
endmodule

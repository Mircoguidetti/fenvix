// generate senza parole chiave, senza begin/end, due istanze
module figlio #(parameter REG=0)(input clk, input a, output reg q);
  reg eop;
  if (REG) always @(*) eop = a;
  else     always @(*) eop = 1'b1;
  always @(posedge clk) q <= ~eop;
endmodule
module al9(input clk, input a, output q0, output q1);
  figlio #(0) u0(.clk(clk), .a(a), .q(q0));
  figlio #(1) u1(.clk(clk), .a(a), .q(q1));
endmodule

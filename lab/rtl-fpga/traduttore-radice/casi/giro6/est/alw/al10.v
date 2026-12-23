// una sola istanza, blocco spento da un parametro
module al10 #(parameter FISSO=0)(input clk, input a, output reg q, output reg eop);
  if (FISSO) always @(*) eop = 1'b1;
  always @(posedge clk) q <= ~a;
endmodule

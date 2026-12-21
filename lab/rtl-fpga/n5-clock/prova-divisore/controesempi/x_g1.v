// Rilettura del giro 8, revisione gstack (gstack/41): g1.v
// due istanze dello stesso modulo con parametri diversi: in u2 il registro r vale solo 4 o tiene se stesso
module sub #(parameter K = 0) (input clk, input c, input [3:0] d, output [3:0] o);
  reg [3:0] r;
  always @(posedge clk) if (c) r <= K ? d : 4'd4;
  assign o = r;
endmodule
module q(input clk, input c, input [3:0] d, output [3:0] o0, output [3:0] o1);
  sub #(1) u1(clk, c, d, o0);
  sub #(0) u2(clk, c, d, o1);
endmodule

module z(input [7:0] a, input e, output [3:0] o); assign o = a[3:0] & {4{e}}; endmodule
module t(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  function [3:0] f(input [7:0] x); f = x & 0; endfunction wire [3:0] w = f(a);
  always @(w) y = c;
endmodule

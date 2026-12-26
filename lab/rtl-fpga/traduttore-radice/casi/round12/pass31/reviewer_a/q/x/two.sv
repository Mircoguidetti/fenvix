module m #(parameter K = 0)(input clk, input [3:0] a, input [7:0] c, output logic [7:0] y);
  wire [3:0] w = K ? (a | ~a) : (a & ~a);
  always @(w) y = c;
endmodule
module t(input clk, input [3:0] a, output [7:0] y, z);
  logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  m #(0) u0(clk, a, c, y); m #(1) u1(clk, a, c, z);
endmodule

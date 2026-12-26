module m(input clk, input [3:0] a, b, input [7:0] c, output logic [7:0] y);
  wire [3:0] w = a & b;
  always @(w) y = c;
endmodule
module t(input clk, input [3:0] a, output [7:0] y, z);
  logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; wire [3:0] n = ~a;
  m u0(clk, a, n, c, y); m u1(clk, 4'hf, a | n, c, z);
endmodule

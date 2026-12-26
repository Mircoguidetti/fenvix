module t(input clk, input [31:0] a, b, input [7:0] d, output logic [7:0] y, z, x);
  wire [31:0] w = a / b; wire [31:0] v = (a % b) + (a / b) * b - a;
  always @(w) y = d;
  always @(v) z = d;
  wire [7:0] q = d / 0; always @(q) x = d;
endmodule

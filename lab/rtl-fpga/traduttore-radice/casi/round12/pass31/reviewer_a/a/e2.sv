module t(input clk, input [31:0] a, b, input [7:0] d, output logic [7:0] y, z);
  wire [63:0] w = a * b; wire [31:0] v = (a * b) ^ (b * a);
  always @(w) y = d;
  always @(v) z = d;
endmodule

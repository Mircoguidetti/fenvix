module t(input clk, input [129:0] a, b, input [7:0] d, output logic [7:0] y, z, x);
  wire [129:0] w = {a[64:0], b[64:0]} >> d; wire v = w[129] & (d > 0); wire v2 = (a < b) & (b < a);
  always @(w) y = d; always @(v) z = d; always @(v2, negedge clk) x = d;
endmodule

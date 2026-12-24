module division_start(input clk, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg [7:0] w); int k; reg [7:0] t [4];
  initial begin k = 3; y = 100 / k; z = 77 % (k + 2); w = 0; for (int i = 0; i < 4; i++) t[i] = 200 / (i + 1); end
  always @(posedge clk) begin y <= y + d / 3; z <= t[d[1:0]] % 7; w <= d / (d[1:0] - d[1:0] + 5); end
endmodule

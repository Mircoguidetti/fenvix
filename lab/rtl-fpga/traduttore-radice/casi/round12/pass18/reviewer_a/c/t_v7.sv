module t_v7(input clk, input [2:0] i, input [15:0] a, output reg [3:0] y, z, w, k);
  wire [0:15] n = a; wire [19:4] h = a;
  always_comb begin y = n[i +: 4]; z = n[i+4 -: 4]; w = h[i+4 +: 4]; k = n[4:7]; end
endmodule

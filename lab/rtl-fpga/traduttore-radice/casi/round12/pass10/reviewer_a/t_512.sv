module t_512(input clk, input [511:0] r, output reg [10:0] fz, output reg z); integer k;
 always @* begin fz = 0; for (k = 511; k >= 0; k = k - 1) if (!r[k]) fz = k; end always @(posedge clk) z <= fz[3]; endmodule

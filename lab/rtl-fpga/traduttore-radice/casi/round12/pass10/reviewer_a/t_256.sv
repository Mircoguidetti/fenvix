module t_256(input clk, input [255:0] r, output reg [10:0] fz, output reg z); integer k;
 always @* begin fz = 0; for (k = 255; k >= 0; k = k - 1) if (!r[k]) fz = k; end always @(posedge clk) z <= fz[3]; endmodule

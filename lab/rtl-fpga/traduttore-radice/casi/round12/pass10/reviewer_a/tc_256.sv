module tc_256(input clk, input [255:0] r, output reg [10:0] fz, output reg [10:0] pc); integer k;
 always @* begin fz = 0; pc = 0; for (k = 255; k >= 0; k = k - 1) begin if (!r[k]) fz = k; pc = pc + r[k]; end end endmodule

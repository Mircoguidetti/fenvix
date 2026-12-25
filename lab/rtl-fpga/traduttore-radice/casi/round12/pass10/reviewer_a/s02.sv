module s02(input clk, input [1023:0] d, input [9:0] i, input [9:0] j, input we, output reg [1023:0] r, output [31:0] q, output reg [9:0] fz, output reg [10:0] pc);
 integer k; assign q = r[j +: 32];
 always @(posedge clk) begin if (we) r[i -: 16] <= d[j +: 16]; else r <= r ^ {d[1022:0], d[1023]}; end
 always @* begin fz = 0; pc = 0; for (k = 1023; k >= 0; k = k - 1) begin if (!r[k]) fz = k; pc = pc + r[k]; end end endmodule
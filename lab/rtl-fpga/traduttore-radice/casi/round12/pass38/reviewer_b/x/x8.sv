
module x8(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
wire [7:0] s [4]; for (genvar g = 0; g < 4; g++) begin : G if (g == 0) assign s[g] = v[0]; else assign s[g] = G[g-1].t + v[g]; wire [7:0] t = s[g] ^ 8'(g); end assign q = G[3].t; assign r = {s[3], s[2], s[1], s[0]};
endmodule

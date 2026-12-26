// the same circuit two times: only the direction of the loop is different. For the standard s[4] is not there, and s[0] stays 8'h55
module a7up (input clk, input [7:0] d, input [4:0] e, output [7:0] y); logic [7:0] s [4]; initial s[0] = 8'h55; for (genvar g = 1; g <= 4; g++) always_ff @(posedge clk) if (e[g]) s[g] <= d; assign y = s[0]; endmodule
module a7dn (input clk, input [7:0] d, input [4:0] e, output [7:0] y); logic [7:0] s [4]; initial s[0] = 8'h55; for (genvar g = 4; g >= 1; g--) always_ff @(posedge clk) if (e[g]) s[g] <= d; assign y = s[0]; endmodule
module a7v (input clk, input [4:0] d, input [4:0] e, output y); logic [3:0] s; initial s[0] = 1; for (genvar g = 4; g >= 1; g--) always_ff @(posedge clk) if (e[g]) s[g] <= d[g]; assign y = s[0]; endmodule

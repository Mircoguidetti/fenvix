// bits turned around, one place off: the first round writes s[4], that is not there. For the standard s[0] stays 1
module a9v (input clk, input [3:0] d, input e, output y); logic [3:0] s; initial s[0] = 1; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (e) s[4-g] <= d[g]; assign y = s[0]; endmodule
module a9a (input clk, input [7:0] d [4], input e, output [7:0] y); logic [7:0] s [4]; initial s[0] = 8'h55; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (e) s[4-g] <= d[g]; assign y = s[0]; endmodule
module a9b (input clk, input [7:0] d, input [3:0] e, output [7:0] y); logic [7:0] s [4]; initial s[0] = 8'h55; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (e[g]) s[4-g] <= d; assign y = s[0]; endmodule
module a9l #(parameter N = 4) (input clk, input [7:0] d, input [N-1:0] e, output [7:0] y); logic [7:0] s [N]; initial s[0] = 8'h55; for (genvar g = 0; g < N; g++) always_ff @(posedge clk) if (e[g]) s[g] <= d; assign y = s[N-1]; endmodule
module a9f (input clk, input [7:0] d, input [5:0] e, output [7:0] y, z); a9l #(2) u(clk, d, e[1:0], y); a9l #(6) v(clk, d, e, z); endmodule

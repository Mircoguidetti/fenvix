module a1 (input clk, input [7:0] d [5], output [7:0] y); logic [7:0] s [4]; for (genvar g = 4; g >= 0; g--) always_ff @(posedge clk) s[g] <= d[g]; assign y = s[0]; endmodule
module a2 (input clk, input [7:0] d, input [4:0] e, output [7:0] y); logic [7:0] s [4]; for (genvar g = 0; g < 5; g++) always_ff @(posedge clk) if (e[g]) s[g] <= d + 8'(g); assign y = s[0]; endmodule
module a3 (input clk, input [7:0] d, input [4:0] e, output [7:0] y); logic [7:0] s [4]; for (genvar g = 4; g >= 0; g--) always_ff @(posedge clk) if (e[g]) s[g] <= d + 8'(g); assign y = s[0]; endmodule
module a4_l #(parameter I = 0) (input clk, input [7:0] d, input e, output [7:0] y); logic [7:0] s [4]; always_ff @(posedge clk) begin if (!e) s[0] <= d; if (e) s[I] <= ~d; end assign y = s[0]; endmodule
module a4 (input clk, input [7:0] d, input e, output [7:0] y, z); a4_l #(4) u0(clk, d, e, y); a4_l #(1) u1(clk, d, e, z); endmodule
module a5 (input clk, input [7:0] d, input e, output [7:0] y, z); a4_l #(1) u0(clk, d, e, y); a4_l #(4) u1(clk, d, e, z); endmodule
module a6 (input clk, input [7:0] d, input e, output [3:0] y); logic [3:0] s; for (genvar g = 4; g >= 0; g -= 2) always_ff @(posedge clk) if (e) s[g] <= d[g]; else s[g % 4] <= d[7-g]; assign y = s; endmodule

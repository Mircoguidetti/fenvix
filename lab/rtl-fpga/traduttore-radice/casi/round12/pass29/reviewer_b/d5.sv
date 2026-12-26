module d5a (input clk, output logic p); localparam logic [15:0] V = 16'h8f14; assign p = (V[1 -: 4] >= 1); endmodule
module d5b (input clk, output logic [3:0] p); localparam logic [15:0] V = 16'h8f14; wire [3:0] n = 4'd0; assign p = V[1 -: 4] | n; endmodule
module d5c (input clk, input [3:0] a, output logic [3:0] p); localparam logic [15:0] V = 16'h8f14; wire [3:0] n = 4'd0; assign p = a ^ (V[1 -: 4] | n); endmodule
module d5d (input clk, input [3:0] a, output logic [3:0] p); localparam logic [15:0] V = 16'h8f14; assign p = a ^ V[1 -: 4]; endmodule
module d5e (input clk, input [3:0] a, output logic [3:0] p); localparam logic [15:0] V = 16'h8f14; assign p = a == V[1 -: 4] ? 3 : 0; endmodule

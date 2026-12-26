module d2a (input clk, input [2:0] n, output logic p); localparam logic [32:0] V = 33'h1f06c8f14; always_ff @(posedge clk) p <= (V[0 -: 33] >= n); endmodule
module d2b (input clk, input [2:0] n, output logic [32:0] p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = V[0 -: 33]; endmodule
module d2c (input clk, input [2:0] n, input [32:0] v, output logic p); assign p = (v[0 -: 33] >= n); endmodule
module d2d (input clk, input [2:0] n, output logic [7:0] p); localparam logic [7:0] V = 8'hc5; assign p = V[2 -: 8] + n; endmodule
module d2e (input clk, input [2:0] n, output logic [32:0] p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = V[3 -: 33]; endmodule
module d2f (input clk, input [2:0] n, output logic [3:0] p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = V[1 -: 4] + n; endmodule
module d2g (input clk, input [2:0] n, output logic [3:0] p); localparam logic [15:0] V = 16'h8f14; assign p = V[1 -: 4] + n; endmodule
module d2h (input clk, input [2:0] n, input [32:0] v, output logic [3:0] p); assign p = v[1 -: 4] + n; endmodule
module d2i (input clk, input [2:0] n, output logic [3:0] p); localparam logic [39:0] V = 40'h1f06c8f14; assign p = V[38 +: 4] + n; endmodule
module d2j (input clk, input [2:0] n, output logic [32:0] p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = V[2 +: 33] + n; endmodule

module d4a (input clk, output logic p); localparam logic [15:0] V = 16'h8f14; wire [2:0] n = 3'd1; assign p = (V[1 -: 4] >= n); endmodule
module d4b (input clk, output logic [3:0] p); localparam logic [39:0] V = 40'h1f06c8f14; wire [2:0] n = 3'd1; assign p = V[1 -: 4] + n; endmodule
module d4c (input clk, output logic [3:0] p); localparam logic [39:0] V = 40'hff06c8f1f; wire [2:0] n = 3'd1; assign p = V[38 +: 4] + n; endmodule
module d4d (input clk, output logic [3:0] p); localparam logic [69:0] V = 70'h3ff06c8f1fffffffff; wire [2:0] n = 3'd1; assign p = V[68 +: 4] ^ n; endmodule
module d4e (input clk, output logic [3:0] p); wire [39:0] V = 40'hff06c8f1f; wire [2:0] n = 3'd1; assign p = V[38 +: 4] + n; endmodule
module d4f (input clk, output logic [32:0] p); wire [32:0] V = 33'h1f06c8f14; assign p = V[0 -: 33]; endmodule
module d4g (input clk, output logic p); wire [32:0] V = 33'h1f06c8f14; assign p = V[0 -: 33] >= 1; endmodule
module d4h (input clk, output logic [15:0] p); localparam logic [32:0] V = 33'h1f06c8f14; wire [2:0] n = 3'd1; assign p = V[3 -: 16] ^ n; endmodule
module d4i (input clk, output logic [15:0] p); localparam logic [69:0] V = 70'h3ff06c8f1fffffffff; wire [2:0] n = 3'd1; assign p = V[3 -: 16] ^ n; endmodule
module d4j (input clk, output logic [32:0] p); localparam logic [32:0] V = 33'h1f06c8f14; wire [2:0] n = 3'd1; assign p = V[20 -: 33] ^ n; endmodule
module d4k (input clk, output logic [39:0] p); localparam logic [39:0] V = 40'h1f06c8f14; wire [2:0] n = 3'd1; assign p = V[7 -: 40] ^ n; endmodule

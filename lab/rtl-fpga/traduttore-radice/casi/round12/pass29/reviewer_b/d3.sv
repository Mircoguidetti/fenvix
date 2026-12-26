module d3a (input clk, output logic p); localparam logic [32:0] V = 33'h1f06c8f14; wire [2:0] n = 3'd1; always_ff @(posedge clk) p <= (V[0 -: 33] >= n); endmodule
module d3b (input clk, output logic [63:0] p); localparam logic [32:0] V = 33'h1f06c8f14; wire [2:0] n = 3'd1; always_ff @(posedge clk) p <= (V[0 -: 33] >= n); endmodule
module d3c (input clk, input [2:0] c, output logic p, output logic [95:0] q); localparam logic [32:0] V = 33'h1f06c8f14; wire [2:0] n = 3'd1; always_ff @(posedge clk) p <= (V[0 -: 33] >= n); assign q = {V[c], V[32 -: 33]}; endmodule
module d3d (input clk, output logic p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = (V[0 -: 33] >= 1); endmodule
module d3e (input clk, input [2:0] n, output logic p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = (V[0 -: 33] >= 33'(n)); endmodule
module d3f (input clk, input [2:0] n, output logic [32:0] p); localparam logic [32:0] V = 33'h1f06c8f14; assign p = V[0 -: 33] ^ 33'(n); endmodule
module d3g (input clk, input [2:0] c, output logic p, output logic q); localparam logic [32:0] V = 33'h1f06c8f14; always_ff @(posedge clk) p <= (V[0 -: 33] >= 1); assign q = V[c]; endmodule

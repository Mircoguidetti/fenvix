module sa(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
localparam string S = "ab\"c"; localparam string S2 = {S, "x"}; localparam string U [0:1] = '{"p", "qq"};
localparam int D [0:3] = '{default: 7}; localparam int D2 [0:3] = '{1: 5, default: 7}; localparam shortint X [2:3] = '{2{16'd9}};
typedef struct packed {logic [3:0] a; logic b;} st; localparam st P [0:1] = '{'{a: 4'h3, b: 1}, '{4'h5, 1'b0}};

always @(posedge clk) q <= D[a];
endmodule

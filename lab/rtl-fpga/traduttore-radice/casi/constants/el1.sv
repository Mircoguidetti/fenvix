module el1(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
localparam int T [0:3] = '{1, 2, 4, 8}; localparam [7:0] V [1:0] = '{8'h11, 8'h22}; always @(posedge clk) q <= T[i[1:0]] + V[a];
endmodule

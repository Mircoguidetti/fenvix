module d18_param_arr(input clk, input [1:0] a, output reg [7:0] q); localparam logic [7:0] T [0:3] = '{8'h11, 8'h22, 8'h7f, 8'hC3}; localparam logic [3:0][7:0] U = 32'hDEADBEEF; always @(posedge clk) q <= T[a] ^ U[a];
endmodule

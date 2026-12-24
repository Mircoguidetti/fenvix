module i25_mem_signed(input clk, input signed [3:0] a, input [2:0] i, input [2:0] j, output reg [7:0] q); reg signed [3:0] m [0:7]; always @(posedge clk) begin m[i] <= a; q <= m[j] + a; end endmodule

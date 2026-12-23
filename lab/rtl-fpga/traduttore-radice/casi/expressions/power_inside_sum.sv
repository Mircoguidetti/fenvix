module power_inside_sum(input clk, input [3:0] a0, input [4:0] a1, input signed [7:0] a2, input signed [2:0] a3, output reg [3:0] p, output reg [40:0] q, output reg [4:0] r);
 always @(posedge clk) begin p <= (2 ** a1) >> 3; q <= 2 ** a1 - 1;  r <= {2 ** a0 + 5'd2 ** a2}; end
endmodule

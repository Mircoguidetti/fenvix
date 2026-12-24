module d08_overlap_partial(input clk, input [7:0] a, input [2:0] i, input [2:0] j, input c, output reg [7:0] q); always @(posedge clk) begin q <= a; q[3:0] <= ~a[7:4]; if (c) q[i] <= a[0]; q[j] <= a[1]; end
endmodule

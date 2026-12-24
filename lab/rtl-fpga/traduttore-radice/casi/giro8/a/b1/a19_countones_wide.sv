module a19_countones_wide(input clk, input [130:0] a, output reg [9:0] q, output reg [7:0] c);
always @(posedge clk) begin q <= $countones(a) + $clog2(a[40:0]); c <= $countbits(a[69:0], 1'b1); end
endmodule

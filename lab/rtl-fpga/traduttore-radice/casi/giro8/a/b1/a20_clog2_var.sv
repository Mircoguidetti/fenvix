module a20_clog2_var(input clk, input [15:0] a, output reg [9:0] q);
always @(posedge clk) q <= $clog2(a);
endmodule

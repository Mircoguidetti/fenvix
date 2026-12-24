module b33_unused_edge(input clk, input en, input [3:0] d, output reg [3:0] q);
always @(posedge clk or posedge en) q <= q + d;
endmodule

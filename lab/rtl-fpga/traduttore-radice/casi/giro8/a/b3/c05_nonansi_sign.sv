module c05_nonansi_sign(clk, a, b, q, r); input clk; input [3:0] a; input signed [3:0] b; output signed [7:0] q; output [7:0] r;
wire signed [3:0] a; wire [3:0] b; reg [7:0] q; reg signed [7:0] r;
always @(posedge clk) begin q <= a; r <= b * 3; end
endmodule

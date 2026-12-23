module cc #(parameter P = 3)(input clk, input [7:0] x, output reg [15:0] y); reg [P+2:0] r; always @(posedge clk) begin r <= x; y <= r; end endmodule 
module j_ovr1_rng2(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 cc #(.P('1)) u(clk, d, q);
endmodule

module cc #(parameter P = 3)(input clk, input [7:0] x, output reg [15:0] y); generate if ($bits(P) == 1) begin always @(posedge clk) y <= x; end else begin always @(posedge clk) y <= x + 100; end endgenerate endmodule 
module i_ovr1_bits(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 cc #(.P('1)) u(clk, d, q);
endmodule

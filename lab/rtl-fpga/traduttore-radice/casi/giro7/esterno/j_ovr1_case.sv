module cc #(parameter P = 3)(input clk, input [7:0] x, output reg [15:0] y); generate case (P) 1: always @(posedge clk) y <= x; default: always @(posedge clk) y <= x + 100; endcase endgenerate endmodule 
module j_ovr1_case(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 cc #(.P('1)) u(clk, d, q);
endmodule

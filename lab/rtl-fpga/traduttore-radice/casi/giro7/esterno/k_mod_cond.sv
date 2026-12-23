module cc #(parameter W = 0)(input clk, input [7:0] x, output reg [15:0] y); reg [(W ? W : 4)-1:0] r; always @(posedge clk) begin r <= x; y <= r; end endmodule 
module k_mod_cond(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 cc #(.W('1)) u(clk, d, q);
endmodule

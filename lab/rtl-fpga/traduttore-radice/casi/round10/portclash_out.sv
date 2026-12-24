module portclash_out(input clk, input [7:0] a, input [7:0] b, output reg [7:0] o [0:1], output reg [7:0] \o[0] );
 always @(posedge clk) begin o[0] <= a; o[1] <= b; \o[0] <= a ^ b; end
endmodule

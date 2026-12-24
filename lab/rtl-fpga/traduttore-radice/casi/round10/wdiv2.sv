module wdiv2(input clk, input [7:0] a, output reg [6:0] seg);
 localparam [6:0] T [0:15] = '{7'h3f,6,7'h5b,7'h4f,7'h66,7'h6d,7'h7d,7,7'h7f,7'h6f,0,0,0,0,0,0}; always @(posedge clk) seg <= T[a/16'd20];
endmodule

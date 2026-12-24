module b31_wrong_polarity2(input clk, input rst, input [3:0] d, output reg [3:0] q);
always @(posedge clk or negedge rst) if (rst) q <= d; else q <= 4'd6;
endmodule

module b32_posrst_neglevel(input clk, input rst, input [3:0] d, output reg [3:0] q);
always @(posedge clk or posedge rst) if (~rst) q <= 4'd6; else q <= d;
endmodule

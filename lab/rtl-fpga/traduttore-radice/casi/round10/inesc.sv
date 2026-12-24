module inesc(input clk, input [7:0] \d//x , output reg [7:0] y);
 always @(posedge clk) y <= \d//x ;
endmodule

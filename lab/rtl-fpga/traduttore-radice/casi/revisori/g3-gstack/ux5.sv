module t(input clk, input [2:0] s, input [3:0] x, output reg [3:0] a);
 always_ff @(posedge clk) unique if (s==0) a <= x; else if (s==1) a <= ~x; 
endmodule

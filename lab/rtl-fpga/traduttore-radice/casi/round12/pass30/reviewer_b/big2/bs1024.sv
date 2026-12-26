// t - clk=2
module t(input clk,input [1023:0] d,input [9:0] s,output reg [1023:0] q); always @(posedge clk) q<=(d>>s)|(d<<(11'd1024-s)); endmodule
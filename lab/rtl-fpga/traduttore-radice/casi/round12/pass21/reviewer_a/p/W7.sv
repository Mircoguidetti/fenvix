 package aes; typedef logic [7:0] T; localparam T S[16]='{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,0}; function automatic T sub(input T x); return S[x[3:0]]^S[x[7:4]]; endfunction localparam T K=sub(8'h21); endpackage 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=a^aes::K; assign h=a^1;
endmodule

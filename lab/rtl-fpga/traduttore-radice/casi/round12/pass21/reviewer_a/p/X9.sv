
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [3:0] idx(input logic [7:0] x); return x[5:2]; endfunction localparam logic [7:0] T[16]='{0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15}; localparam R=T[idx(8'h1c)]; assign g=R; assign h=7;
endmodule

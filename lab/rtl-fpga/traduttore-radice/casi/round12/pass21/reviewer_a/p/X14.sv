 package q; function automatic logic [7:0] f(input logic [3:0] x); logic [7:0] m[4]; m='{1,3,5,4}; return m[x[1:0]]; endfunction localparam P=f(2); endpackage 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=q::P; assign h=5;
endmodule


module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [7:0] f(input logic [3:0] x); logic [7:0] m[4]; m='{1,2,3,4}; return m[x[3:2]]; endfunction localparam logic [7:0] P=f(8); assign g=P; assign h=3;
endmodule

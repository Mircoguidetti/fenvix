
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [7:0] f(input int x); logic [7:0] m[4]; for (int i=0;i<4;i++) m[i]=i*3; return m[x[1:0]]; endfunction localparam logic [7:0] P=f(2); assign g=P; assign h=6;
endmodule

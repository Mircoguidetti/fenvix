
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [7:0] tb(input [2:0] i); logic [7:0] m[8]; for (int k=0;k<8;k++) m[k]=k*k; return m[i]; endfunction assign g=tb(a[2:0]); assign h=a[2:0]*a[2:0];
endmodule

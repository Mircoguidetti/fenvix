primitive pmx(o,a,b); output o; input a,b; table 0 0:0; 0 1:1; 1 0:1; 1 1:0; endtable endprimitive
module tu1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire o; pmx #3 u(o,a[0],a[1]); assign y=o; assign e=a[0]^a[1]; endmodule 

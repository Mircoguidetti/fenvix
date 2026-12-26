 primitive mx(o,s,x,y); output o; input s,x,y; table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; ? 1 1 : 1; ? 0 0 : 0; endtable endprimitive 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire o; mx u(o,c,a[0],b[0]); assign g=o; assign h=c?b[0]:a[0];
endmodule

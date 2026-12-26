
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam bit [3:0] rom[2][3]='{'{1,2,3},'{4,5,6}}; assign g=rom[c][a[1:0]==3?0:a[1:0]]; assign h=c*3+1+(a[1:0]==3?0:a[1:0]);
endmodule

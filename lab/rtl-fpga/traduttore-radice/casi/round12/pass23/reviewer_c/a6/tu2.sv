
module tu2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire o; xor #3 u(o,a[0],a[1]); assign y=o; assign e=a[0]^a[1]; endmodule 

module x4(input tri1 c, output o); assign o=c; endmodule
module tz4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire o; x4 u(,o); assign y=o; assign e=1; endmodule 

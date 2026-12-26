
module tr13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef logic [7:0] b8; assign y=b8'({<<4{a}}); assign e={a[3:0],a[7:4],a[11:8],a[15:12]}&8'hff; endmodule 

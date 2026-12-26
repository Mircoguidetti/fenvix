module ra1(input clk, input [32:0] v, output logic [63:0] o1); wire signed [6:0] c = 7'h7f; assign o1 = $signed((({2{1'sh1}} % (70'sh0 <<< c)) > v)); endmodule

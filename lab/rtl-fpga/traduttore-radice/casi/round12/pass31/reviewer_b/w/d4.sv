module sb(input [7:0] p = 8'h3c, output [7:0] q); assign q = p + 1; endmodule
module d4(input clk, input [3:0] a, output [7:0] y); wire [7:0] w; assign w[3:0]=a; sb s(.p(w),.q(y)); endmodule

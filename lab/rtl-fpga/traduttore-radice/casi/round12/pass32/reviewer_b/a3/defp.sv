module dp #(parameter P=3, localparam Q=P*2)(input [7:0] a, output [Q-1:0] y); assign y=a*P; endmodule
module defp(input clk, input [7:0] a, output [5:0] y, output [9:0] z); dp u(a,y); dp v(a,z); defparam v.P=5; endmodule

module q5 #(parameter type T=logic [3:0])(input T i, output T o); assign o=~i; endmodule
module tx5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] o; q5 #(.T(logic [7:0])) u(a[7:0],o); assign y=o; assign e=8'(~a[7:0]); endmodule 

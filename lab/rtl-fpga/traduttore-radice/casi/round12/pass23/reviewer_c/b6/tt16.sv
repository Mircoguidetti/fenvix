module p16 #(parameter type T=logic)(input T i, output T o); assign o=i; endmodule
module tt16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; wire q; p16 #(.T(logic [15:0])) u(a,o); p16 v(a[0],q); assign y={o,q}; assign e={a,a[0]}; endmodule 

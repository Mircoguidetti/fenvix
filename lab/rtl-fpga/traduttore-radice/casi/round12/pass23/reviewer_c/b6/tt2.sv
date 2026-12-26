module p2 #(parameter type T=logic [7:0])(input T i, output [31:0] o); assign o=i; endmodule
module tt2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o,q; p2 #(.T(byte)) u(a[7:0],o); p2 v(a[7:0],q); assign y={o,q}; assign e={{24{a[7]}},a[7:0],24'd0,a[7:0]}; endmodule 

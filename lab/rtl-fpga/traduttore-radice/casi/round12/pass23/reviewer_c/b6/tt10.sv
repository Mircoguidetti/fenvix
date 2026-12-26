module p10 #(parameter real R=1.0)(output [31:0] o); assign o=int'(R*10); endmodule
module tt10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o,q; p10 #(.R(1)) u(o); p10 #(.R(1.5)) v(q); assign y={o,q}; assign e={32'd10,32'd15}; endmodule 

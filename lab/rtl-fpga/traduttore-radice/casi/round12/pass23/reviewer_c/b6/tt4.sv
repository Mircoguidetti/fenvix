module p4 #(parameter A=0)(output [63:0] o); assign o={A,A}; endmodule
module tt4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [63:0] o,q; p4 #(.A(8'd5)) u(o); p4 #(.A(16'd5)) v(q); assign y={o[31:0],q[31:0]}; assign e={16'd0,16'h0505,32'h00050005}; endmodule 

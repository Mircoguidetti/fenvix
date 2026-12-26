module p3 #(parameter A=0)(output [31:0] o); assign o=~A; endmodule
module tt3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o,q; p3 #(.A(8'd5)) u(o); p3 #(.A(5)) v(q); assign y={o,q}; assign e={24'hffffff,8'hfa,32'hfffffffa}; endmodule 

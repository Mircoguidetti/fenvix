module p13 #(parameter A="ab")(output [31:0] o); assign o=A; endmodule
module tt13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o,q; p13 #(.A("abc")) u(o); p13 #(.A(16'h6162)) v(q); assign y={o,q}; assign e={32'h00616263,32'h00006162}; endmodule 

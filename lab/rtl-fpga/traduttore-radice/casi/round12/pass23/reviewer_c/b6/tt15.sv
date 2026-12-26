module p15 #(parameter logic [7:0] A[2]='{1,2})(output [31:0] o); assign o={A[0],A[1]}; endmodule
module tt15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o,q; p15 #(.A('{2,1})) u(o); p15 v(q); assign y={o,q}; assign e={32'h201,32'h102}; endmodule 

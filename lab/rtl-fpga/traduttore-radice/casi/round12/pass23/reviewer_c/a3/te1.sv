module x1(input [7:0] v, output [7:0] o); assign o=v; endmodule
module te1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; if(1) begin:g wire [7:0] o; x1 u(.v, .o); logic [7:0] v; assign v=~a; assign y=o; end assign e=a[7:0]; endmodule 

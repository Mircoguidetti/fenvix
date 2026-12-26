
module ts12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; if(1) begin:g wire [7:0] w=v; logic [7:0] v; assign v=~a; assign y=w; end assign e=a[7:0]; endmodule 


module ts30(input clk, en, input [15:0] a, b, output logic [63:0] y, e); struct packed {logic [3:0] a,b;} v; assign v=a; if(1) begin:g wire [3:0] w=v.b; struct packed {logic [3:0] a,b;} v; assign v=~a; assign y=w; end assign e=a[3:0]; endmodule 

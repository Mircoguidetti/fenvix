
module ta8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); type(a) v; type(a[3:0]) w; assign v=a; assign w=a; assign y={v,w}; assign e={a,a[3:0]}; endmodule 

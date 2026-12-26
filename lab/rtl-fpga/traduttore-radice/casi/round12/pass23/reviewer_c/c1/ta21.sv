
module ta21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0][3:0] v; assign v=a; assign y={v[2:1],v[0][2:1],v[3][3]}; assign e={a[11:4],a[2:1],a[15]}; endmodule 

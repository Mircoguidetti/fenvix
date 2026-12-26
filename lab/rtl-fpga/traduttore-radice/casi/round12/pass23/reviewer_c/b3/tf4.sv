
module tf4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4] v; assign v=a; assign y={v[3:0],v[-1:-4],v[-4+:3],v[0-:2]}; assign e={a[7:0],a[2:0],a[4:3]}; endmodule 

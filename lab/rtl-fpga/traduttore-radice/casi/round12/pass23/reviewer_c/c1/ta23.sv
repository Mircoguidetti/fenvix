
module ta23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [1:0] m[4]; always_ff @(posedge clk) m<='{a[1:0],a[3:2],a[5:4],a[7:6]}; assign y={m[0],m[1],m[2],m[3]}; logic [7:0] r; always_ff @(posedge clk) r<={a[1:0],a[3:2],a[5:4],a[7:6]}; assign e=r; endmodule 


module tr10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); struct packed {logic [15:0] q;} s; assign s='{q:8'({<<{a[7:0]}})}; assign y=s; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule 

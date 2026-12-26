
module tr15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] z; assign z={<<{a[7:0]}}; assign y=z; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'h0}; endmodule 

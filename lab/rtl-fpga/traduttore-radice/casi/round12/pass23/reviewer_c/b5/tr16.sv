
module tr16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] z; always_ff @(posedge clk) z<={<<{a[7:0]}}; assign y=z; logic [7:0] r; always_ff @(posedge clk) r<={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; assign e=r; endmodule 

// l5 declared from a driven wire, no default
module s(input clk, input [3:0] e, output logic [3:0] q); logic [3:0] r = e; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input a, output [3:0] y, z); s v(.clk, .e(4'd2), .q(y)); s w(.clk, .e({4{a}}), .q(z)); endmodule

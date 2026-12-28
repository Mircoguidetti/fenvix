// l3 default read by an initial
module s(input clk, input e = 1'b1, output logic [3:0] q); logic [3:0] r; initial r = e ? 4'd3 : 4'd5; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input a, output [3:0] y, z); s v(.clk, .e(1'b0), .q(y)); s w(.clk, .q(z)); endmodule

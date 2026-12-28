// l2 initial reads several things
module s(input clk, input e = 1'b1, output logic [3:0] q); logic [3:0] r = e ? 4'd3 : 4'd5; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input a, output [3:0] x, y, z); s u(.clk, .e(a), .q(x)); s v(.clk, .e(1'b0), .q(y)); s w(.clk, .q(z)); endmodule

interface b(input logic [3:0] e = 4'd9); logic [3:0] r = e; endinterface
module t(input clk, input [3:0] a, output [3:0] o); b i(.e(a)); always_ff @(posedge clk) i.r <= i.r + 1; assign o = i.r; endmodule

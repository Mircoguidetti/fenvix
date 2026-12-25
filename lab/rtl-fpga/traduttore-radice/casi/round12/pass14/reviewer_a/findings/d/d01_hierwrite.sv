module s(input clk, input [7:0] d); logic [7:0] q, z; always_ff @(posedge clk) z <= q + d; endmodule
module t(input clk, input [7:0] d, output [7:0] o); s u(clk,d); always_ff @(posedge clk) u.q <= d ^ u.z; assign o = u.z; endmodule

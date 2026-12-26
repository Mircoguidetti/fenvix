module sn5(input ck, input w, input [7:0] a, output logic [7:0] q); always_ff @(posedge ck iff w) q <= a; endmodule
module rn5(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] k0 = 0; assign h = 0; sn5 x(clk, |((8'd3/k0)+8'd1), a, q); endmodule

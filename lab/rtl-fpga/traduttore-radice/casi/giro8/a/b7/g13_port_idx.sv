module c(input a, input [1:0] b, output y); assign y = a ^ ^b; endmodule
module g13_port_idx(input clk, input [3:0] i, input [15:0] v, output reg q); wire y; c u(.a(v[i + 4'd3]), .b(v[i -: 2]), .y(y)); always @(posedge clk) q <= y; endmodule

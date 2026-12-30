module d14_s #(parameter W = 4, parameter logic [W-1:0] R = '1)(input clk, r, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) q <= r ? R : d; endmodule
module d14(input clk, r, input [15:0] d, output [15:0] q, output [7:0] p); d14_s #(.W(5), .R(5'h13)) a(.clk, .r, .d(d[4:0]), .q(q[4:0])); d14_s #(11) b(clk, r, d[15:5], q[15:5]); d14_s c[1:0](clk, {r, ~r}, d[7:0], p); endmodule

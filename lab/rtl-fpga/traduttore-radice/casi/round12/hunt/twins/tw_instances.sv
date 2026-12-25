module tc #(parameter I = 0)(input clk, en, input [7:0] d, output logic [7:0] q = I); always_ff @(posedge clk) if (en) q <= d; endmodule
module tw_instances(input clk, input en, input [7:0] d, output [7:0] p, q, r); tc #(3) u(clk, en, d, p); tc #(4) v(clk, en, d, q); tc #(4) w(clk, en, d, r); endmodule

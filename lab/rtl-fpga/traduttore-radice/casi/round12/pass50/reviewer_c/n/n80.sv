module n80s (input logic [1:0][7:0] i, output logic [1:0][7:0] o); always_comb begin o = i; o[0] = i[1]; end endmodule
module n80 (input logic clk, input logic [15:0] d, output logic [15:0] y); logic [2:0][15:0] c; assign c[0] = d; n80s a (c[0], c[1]); n80s b (c[1], c[2]); always_ff @(posedge clk) y <= c[2]; endmodule

module t_two1(input clk, input rst, input [7:0] a, output logic [7:0] o, p); // same var, two edges, blocking temp shared
  logic [7:0] tmp; always_ff @(posedge clk) begin tmp = a + 1; o <= tmp; end always_ff @(posedge clk) p <= tmp; endmodule

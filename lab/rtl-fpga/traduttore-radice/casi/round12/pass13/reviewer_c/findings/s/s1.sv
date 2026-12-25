module s1(input clk, input a, b, output logic [7:0] n, output logic [7:0] m);
  logic e; always_comb begin e = 0; if (a | b) e = 1; end
  initial n = 0; always @(posedge e) n <= n + 1;
  logic p = 0; always_ff @(posedge clk) begin p = 0; if (a) p = 1; end
  initial m = 0; always @(posedge p) m <= m + 1;
endmodule

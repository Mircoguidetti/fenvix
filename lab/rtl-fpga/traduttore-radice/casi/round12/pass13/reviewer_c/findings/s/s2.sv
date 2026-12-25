module s2(input clk, input a, b, output logic [7:0] n);
  logic e; always_comb begin e = 0; if (a | b) e = 1; end
  initial n = 0; always @(posedge e) n <= n + 1;
endmodule

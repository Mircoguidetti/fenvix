module top_word_down(input clk, input [6:0] s, input [39:0] d, output logic [6:0] n, output logic lt);
  logic [0:69] r, p;
  always_ff @(posedge clk) begin r[s -: 40] <= d; p <= r; end
  assign n = 7'($countones(r)); assign lt = r < p;
endmodule

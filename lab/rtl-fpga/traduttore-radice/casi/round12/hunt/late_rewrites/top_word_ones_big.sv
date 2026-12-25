module top_word_ones_big(input clk, input [6:0] s, input [69:0] d, output logic [6:0] n, output logic [69:0] sh);
  logic [69:0] r;
  always_comb begin r = d; r[s +: 40] = '1; end
  assign n = 7'($countones(r)); assign sh = r >> 3;
endmodule

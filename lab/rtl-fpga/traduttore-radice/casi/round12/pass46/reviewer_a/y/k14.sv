module k14(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [7:0] sh [4]; always_ff @(posedge clk, negedge rst_n) if (~rst_n) sh <= '{default: 0}; else if (en) sh <= '{a, sh[0], sh[1], sh[2]}; always_comb begin q = 0; foreach (sh[k]) q += sh[k]; o = '1; if (en) o = q; end
endmodule

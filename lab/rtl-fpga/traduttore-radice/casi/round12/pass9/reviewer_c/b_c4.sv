module c4(input clk, rst_n, input [7:0] d, input [2:0] a, input we, te, output logic [7:0] q, output logic [7:0] lq, output logic [7:0] w);
 logic en_l; wire g = clk & en_l; always_latch if (!clk) en_l = we | te;
 logic [7:0] rf[8]; for (genvar i=0;i<8;i++) begin : r logic e; wire gc = clk & e; always_latch if (!clk) e = we & (a == i); always_ff @(posedge gc or negedge rst_n) if (!rst_n) rf[i] <= 8'(i); else rf[i] <= d; end
 always_ff @(posedge g) q <= rf[a] + q; always_latch if (clk) lq = rf[a ^ 3'd1]; assign w = rf[3] - lq;
endmodule

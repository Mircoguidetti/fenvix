module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_ff @(posedge clk) begin q <= d; r <= q; end property p; @(posedge clk) disable iff (!rst_n) en |=> q == $past(d); endproperty assert property (p); cover property (@(posedge clk) we); always_comb assert (^d !== 1'bx) else $error("x");
endmodule

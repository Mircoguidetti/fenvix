module i05(input clk, rst, input [3:0] a, input [1:0] c, output logic [3:0] y, z, w, output logic [7:0] v, output logic p);
 // modules with xmr, always_comb in a function chain, latch inferred from an incomplete case, reg read in the list only
 logic [3:0] n; always_comb case (c) 0: n = a; 1: n = ~a; 2: n = 0; endcase
 always @(c or a) begin y = a; if (c[0]) y = y ^ {4{c[1]}}; end
 always_latch if (rst) z <= 0; else if (c == 3) z <= a;
 always_ff @(posedge clk iff !rst) w <= n + z; assign v = {<<4{ {a, w} }}; always_ff @(posedge clk) p <= ^{y, z, n, w};
endmodule

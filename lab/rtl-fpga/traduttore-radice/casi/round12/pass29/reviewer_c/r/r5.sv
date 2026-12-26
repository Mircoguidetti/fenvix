module r5(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 typedef logic [7:0] row_t [270]; row_t m [2]; row_t t;
 always_comb begin t = m[0]; t[a] = d; t[269] = 7; end
 always @(posedge clk) begin if (w[0]) m[1] <= t; if (w == 2) m[0] <= m[1]; if (w == 0) m[0][a] <= d; q <= m[0][a]; q2 <= m[1][a + 266]; end
endmodule

module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[1024][4]; logic [9:0] ad; always_ff @(posedge clk) begin ad <= {ad[5:0], a}; if (we) m[ad][b[1:0]] <= d; q <= m[ad][a[1:0]]; end assign r = m[ad][0];
endmodule

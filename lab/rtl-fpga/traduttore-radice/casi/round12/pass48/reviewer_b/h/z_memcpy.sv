module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[8], s[8]; always_ff @(posedge clk) begin if (we) m[a[2:0]] <= d; if (en) s <= m; end assign q = s[b[2:0]], r = m[b[2:0]];
endmodule

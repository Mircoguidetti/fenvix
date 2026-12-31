module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[2][8]; logic bk; always_ff @(posedge clk or negedge rst_n) if (!rst_n) bk <= 0; else if (en) bk <= !bk; always_ff @(posedge clk) begin if (we) m[bk][a[2:0]] <= d; q <= m[!bk][b[2:0]]; end assign r = bk;
endmodule

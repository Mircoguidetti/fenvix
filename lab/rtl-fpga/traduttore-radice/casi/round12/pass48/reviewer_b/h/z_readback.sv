module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[16]; always_ff @(posedge clk) begin if (we) m[a] <= m[b] + d; q <= m[a] + m[b]; end assign r = m[a[3:0]][b[2:0]];
endmodule

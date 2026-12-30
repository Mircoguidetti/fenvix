module n3(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [7:0] m [2][3]; always_ff @(posedge clk) begin if (en) m[i[0]] <= '{a, b, a ^ b}; else m[i[0]][i[2:1] % 3] <= s; end assign q = m[1][b[1:0] % 3]; assign o = m[a[0]][0];
endmodule

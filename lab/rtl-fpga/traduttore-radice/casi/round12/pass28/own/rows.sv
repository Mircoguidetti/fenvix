module ra(input clk, rst, input [7:0] a, input [3:0] i, output logic [7:0] q, p);
 logic [7:0] m [2][3][4] = '{default: '0};
 always_ff @(posedge clk) begin if (a[7]) m[a[0]][a[2:1] % 3][i[1:0]] <= a; q <= m[a[0]][a[4:3] % 3][i[3:2]]; end
 logic [7:0] k [2][4]; always_comb begin k[0] = '{a, a + 1, a + 2, 3}; k[1] = '{default: a}; if (i[0]) k[1] = '{1, 2, 3, a}; p = k[i[3]][i[2:1]]; end
endmodule
module rb(input clk, rst, input [7:0] a, input [3:0] i, output logic [7:0] q);
 logic [7:0] m [2][4]; always_ff @(posedge clk) if (rst) begin m[0] <= '{default: 0}; m[1] <= '{4, 5, 6, a}; end else if (a[7]) m[a[0]][i[1:0]] <= a;
 assign q = m[i[3]][i[3:2]];
endmodule
module rc(input clk, input [7:0] a, input [3:0] i, output logic [7:0] q);
 logic [7:0] m [1:0][5:2] = '{'{1, 2, 3, 4}, '{5, 6, 7, 8}}; always_ff @(posedge clk) if (a[7]) m[a[0]][{1'b0, i[1:0]} + 2] <= a; assign q = m[i[3]][{1'b0, i[3:2]} + 2];
endmodule

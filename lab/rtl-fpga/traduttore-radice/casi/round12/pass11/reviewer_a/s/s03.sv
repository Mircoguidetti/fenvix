module s03(input clk, input [7:0] a, b, input [1:0] i, output logic [7:0] y [4], output logic [7:0] z, w);
 logic [7:0] m [4], n [0:3], d2 [2][3];
 always_ff @(posedge clk) begin m <= '{a, b, a ^ b, 8'd7}; n[1:2] <= m[2:3]; n[0] <= m[i]; n[3] <= '1; end
 always_comb begin y = '{0: m[3], 2: n[1], default: a}; d2 = '{'{a, b, 8'd1}, '{default: 8'h5a}}; d2[1][i[0]] = b; z = d2[i[1]][i]; w = d2[1][1] + d2[0][2]; end
endmodule

module s1(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [3][300];
 always_ff @(posedge clk) begin if (w == 0) m[1] <= '{default: 0}; if (w[1]) m[a][{a,d[5:0]}] <= d; if (w == 1) m[2] <= '{default: 0}; q <= m[1][{a,d[5:0]}]; q2 <= m[2][{a,d[5:0]}]; end
endmodule

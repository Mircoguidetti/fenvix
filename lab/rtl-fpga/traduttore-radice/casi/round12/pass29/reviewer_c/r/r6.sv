module r6(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][300], x[300];
 always_comb begin m[0] = '{default: d}; m[1] = '{default: 8'(d+1)}; m[1][a] = 9; end
 always @(posedge clk) begin q <= m[w[0]][a]; q2 <= m[1][{w,a}]; end
endmodule

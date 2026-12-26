module r1(input clk, input we, input [1:0] w, input [9:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [3][300] = '{default:'0};
 always_ff @(posedge clk) begin if (we) begin if (w == 3) m[1] <= m[2]; else m[w][a % 300] <= d; end q <= m[1][a % 300]; q2 <= m[2][a%300]; end
endmodule

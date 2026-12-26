module s3(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [3][300] = '{default: '0};
 always @(posedge clk) if (w == 0) m[1] <= '{default: 0}; else if (a < 3) m[a][{a,d[5:0]}] <= d;
 always @(negedge clk) begin q <= m[1][{a,d[5:0]}]; q2 <= m[2][{w,d[5:0]}]; end
endmodule

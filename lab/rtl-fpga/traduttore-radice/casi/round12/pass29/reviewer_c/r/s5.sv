module s5(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][300];
 always @(posedge clk) if (w == 0) m[1] <= '{default: 0}; else if (w == 1) m[1][{a,d[5:0]}] <= d;
 always @(posedge clk) if (w == 2) m[0] <= '{default: 0}; else if (w == 3) m[0][{a,d[5:0]}] <= d;
 always @(negedge clk) begin q <= m[1][{a,d[5:0]}]; q2 <= m[0][{w,d[5:0]}]; end
endmodule

module s6(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][300]; 
 always_comb begin m[0] = '{default: '0}; m[0][{a,d[5:0]}] = d; end
 always_latch begin if (!clk && w[0]) m[1] = '{default: '0}; if (!clk && w[1]) m[1][{a,d[5:0]}] = d; end
 always @(posedge clk) begin q <= m[1][{a,d[5:0]}]; q2 <= m[0][{w,d[5:0]}]; end
endmodule

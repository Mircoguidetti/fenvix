module t3_300(input clk, input [8:0] a, input [7:0] d, input r, w, output logic [7:0] q, q2);
 logic [7:0] m [2][300];
 always_latch if (clk & r) m[0] = '{default: d};
 always_latch if (!clk & w) m[1] = '{default: ~d};
 always_ff @(posedge clk) begin q <= m[0][a % 300]; q2 <= m[1][a % 300]; end
endmodule

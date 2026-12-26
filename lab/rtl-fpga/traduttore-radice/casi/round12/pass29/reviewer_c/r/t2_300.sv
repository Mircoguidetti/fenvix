module t2_300(input clk, input [8:0] a, input [7:0] d, input r, w, output logic [7:0] q, q2);
 logic [7:0] m [2][300];
 always_ff @(posedge clk) if (r) m[0] <= '{default: 8'h1}; else if (w) m[0][a % 300] <= d;
 always_ff @(posedge clk) if (r) m[1] <= '{default: 8'h2}; else if (!w) m[1][a % 300] <= ~d;
 always_ff @(negedge clk) begin q <= m[0][a % 300]; q2 <= m[1][a % 300]; end
endmodule

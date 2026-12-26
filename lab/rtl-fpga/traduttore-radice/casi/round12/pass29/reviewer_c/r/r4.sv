module r4(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2][260];
 always @(posedge clk) if (w[0]) m[0] <= '{default: d};
 always @(posedge clk) if (w[1]) m[1] <= m[0];
 always @(posedge clk) begin q <= m[0][a + 256]; q2 <= m[1][a]; end
endmodule

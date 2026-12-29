
module x21(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] m [256]; initial for (int k = 0; k < 256; k++) m[k] = k * 7 + 3; always_ff @(posedge clk) q <= m[a]; assign r = m[b];
endmodule

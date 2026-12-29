module p15(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] m [4]; always_ff @(posedge clk) if (rst) m <= '{default: 0}; else begin if (v) m[i]++; if (32'(x) * y == 32'h9c41) m[j] <= 0; end assign q = m[i]; assign r = m[j];
endmodule

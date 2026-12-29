
module x3(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] m [4], n [4]; always_ff @(posedge clk) begin if (e) m <= n; else m[i] <= a; n[j] <= m[i]; end assign q = n[i]; assign r = 32'(m == n);
endmodule

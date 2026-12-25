module jj1(input clk, input [31:0] a, b, input [4:0] s, output logic [31:0] y, z, output logic [63:0] w, output logic l);
 int i, j; always_ff @(posedge clk) begin i <= a; j <= b; y <= i / (j | 1); z <= i % (j | 1); w <= i * j; l <= (i - j) < 0; end endmodule

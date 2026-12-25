module aa13(input clk, input rst, input signed [15:0] a, b, output logic signed [31:0] y, output logic signed [31:0] s);
 int i, j; always_ff @(posedge clk) if (rst) begin y <= 0; s <= 0; i <= 0; j<= 0; end else begin i <= i + 1; j <= i - a; y <= a * b; s <= s + y + j; end
endmodule

module z2(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x = 0; always @(posedge clk) x = x + 1; always @(posedge clk) begin : p integer i; for (i = 0; i < 8; i = i + 1) q[i] <= x[7 - i]; end assign r = x; always @(x) s = x ^ 8'hff;
endmodule

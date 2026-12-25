module e2(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] n; always_ff @(posedge clk) n <= n + 1;
 always @({a[3:0]}) q = n; endmodule

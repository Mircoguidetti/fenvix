module z04(input clk, input [4:0] n, input [31:0] d, output logic [31:0] m, l, h, output logic [31:0] w); // mask builders
 always_comb begin m = (1 << n) - 1; l = ~('1 << n); h = '1 >> (32 - n); w = d & {32{1'b1}} >> n; end endmodule

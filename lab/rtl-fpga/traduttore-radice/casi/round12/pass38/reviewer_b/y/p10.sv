module p10(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] s [3]; always_ff @(posedge clk) begin s[0] = a; for (int k = 2; k > 0; k--) s[k] = s[k-1]; q <= s[2] + (32'(x) * y == 32'h9c41); end assign r = 0;
endmodule

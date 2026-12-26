module x2(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] t; always_ff @(posedge clk) begin t = a; t[3:0] += b[3:0]; q <= t; t <<= 1; r <= t; end
always_ff @(posedge clk) begin s[0] <= a[0]; s[b[2:0]] <= a[1]; s[7] <= ~s[7]; end
endmodule

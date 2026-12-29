module m3(input clk, input signed [7:0][15:0] a, b, output logic signed [39:0] q);
logic signed [39:0] s; always_comb begin s = 0; for (int i = 0; i < 8; i++) s += $signed(a[i]) * $signed(b[i]); end always_ff @(posedge clk) q <= s;
endmodule

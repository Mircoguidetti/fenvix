module t(input clk, input [2:0] h, input [95:0] d, input we, output logic [95:0] q);
logic [95:0] m [4]; logic [1:0] k [4]; int i;
always_ff @(posedge clk) begin for (i = 0; i < 4; i = i + 1) if (d[i]) m[k[i]] = d + 96'(i); if (we) k[h[1:0]] <= h[2:1]; q <= m[$sampled(h[1:0])]; end
endmodule

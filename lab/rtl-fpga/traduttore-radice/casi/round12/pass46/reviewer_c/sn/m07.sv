module m07(input clk, input [255:0] d, input [4:0] byte_off, input [5:0] len, output logic [255:0] q, output logic [31:0] k); // aligner with a tail mask
always_comb k = ((33'd1 << len) - 1) << byte_off; always_ff @(posedge clk) for (int i = 0; i < 32; i++) q[8*i+:8] <= k[i] ? d[8*((i - byte_off) % 32) +: 8] : 8'h0; endmodule

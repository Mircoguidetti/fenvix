module p13(input clk, input [4:0] i, input [23:0] v, output logic b, output logic [2:0] f); // index into 24 bits; field of 3 bits by product
always_ff @(posedge clk) begin b <= v[i]; f <= v[i * 3 +: 3]; end endmodule

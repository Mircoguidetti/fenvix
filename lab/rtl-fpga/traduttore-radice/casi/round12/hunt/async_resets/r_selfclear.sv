module r_selfclear(input clk, input [3:0] d, output logic [3:0] q); wire c = q == 4'd11; always_ff @(posedge clk or posedge c) if (c) q <= 0; else q <= q + d; endmodule

module mrst(input clk, arst, srst, input [7:0] a, output logic [7:0] q); wire r = arst | srst; always_ff @(posedge clk or posedge r) if (r) q <= 8'h5a; else q <= q + a; endmodule

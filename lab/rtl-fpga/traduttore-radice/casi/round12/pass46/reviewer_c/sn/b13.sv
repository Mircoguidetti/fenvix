module b13(input clk, rst_n, input [7:0] d, output logic [7:0] q); // reset by a wire that is made of two resets, clear in the same condition
logic por; wire arst_n = rst_n & ~por; always_ff @(posedge clk) por <= d == 8'hff; always_ff @(posedge clk or negedge arst_n) if (!arst_n) q <= 8'h5; else q <= q + d; endmodule

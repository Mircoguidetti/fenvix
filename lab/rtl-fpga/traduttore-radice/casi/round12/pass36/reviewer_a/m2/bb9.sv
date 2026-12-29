module bb9(input logic clk, input logic [31:0] a, output logic [31:0] q); always_ff @(posedge clk) q <= {a[7:0], a[15:8], a[23:16], a[31:24]} ^ {4{a[3:0], 4'(a[7:4]+1)}}; endmodule

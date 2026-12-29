module t(input logic clk, input logic [127:0] d, output logic [127:0] q);
 logic [127:0] r; always_ff @(posedge clk) for (int i=0;i<128;i++) r[i] <= r[127-i] ^ d[i];
 assign q = r; endmodule

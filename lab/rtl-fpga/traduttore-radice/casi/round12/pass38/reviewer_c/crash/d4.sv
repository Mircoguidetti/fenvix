module d4(input logic clk, input logic [99:0] r, input logic [6:0] b, output logic [7:0] q);
  logic [7:0] p [128]; assign p[0] = 0; for (genvar i=1;i<128;i++) assign p[i] = p[i-1] + 8'(r[i%100]); always_ff @(posedge clk) q <= p[b];
endmodule

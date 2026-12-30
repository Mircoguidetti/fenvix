// decompressor / compactor of 64 bytes by mask with running index; shuffle
module t06_256 #(parameter N=256)(input logic clk, input logic [N-1:0] m, input logic [N-1:0][7:0] d, input logic dir, output logic [N-1:0][7:0] q, output logic [9:0] c);
 always_ff @(posedge clk) begin int k; logic [N-1:0][7:0] t; k=0; t='0; for (int i=0;i<N;i++) begin if (m[i]) begin if (dir) t[k] = d[i]; else t[i] = d[k]; k++; end else if (!dir) t[i] = q[i]; end q <= t; c <= 7'(k); end endmodule

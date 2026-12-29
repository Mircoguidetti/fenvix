module fa9(input logic clk, input logic [31:0] v, input logic [2:0] n, output logic [7:0] q); always_ff @(posedge clk) begin q<='0; for (int i=0;i<8;i++) if (i<n) q[i]<=v[n*4-i]; end endmodule

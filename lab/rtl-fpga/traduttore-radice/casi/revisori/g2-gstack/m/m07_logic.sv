module q(input clk, input [31:0] i_b, output reg [31:0] o_c);
  logic [31:0] w; genvar k;
  generate for(k=0; k<32; k=k+1) begin : bit_reversal_cpuop assign w[k] = i_b[31-k]; end endgenerate
  always @(posedge clk) o_c <= w;
endmodule

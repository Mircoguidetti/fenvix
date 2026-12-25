module se_preinc_index(input clk, input [7:0] d, output logic [15:0] q);
  logic [3:0] p;
  always_ff @(posedge clk) begin p = d[3:0]; q[++p] = d[7]; q[p++] = d[6]; q[p--] ^= 1; end
endmodule

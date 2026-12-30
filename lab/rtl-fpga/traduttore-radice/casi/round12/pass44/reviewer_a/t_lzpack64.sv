module lzpack(input clk, input [63:0][15:0] d, output logic [1023:0] q, output logic [10:0] len);
 logic [1023:0] b; logic [10:0] p; always_comb begin b='0; p='0; for (int i=0;i<64;i++) begin if (d[i][15:8]==0) begin b[p +: 8] = d[i][7:0]; p = p + 8; end else begin b[p +: 16] = d[i]; p = p+16; end end end always_ff @(posedge clk) begin q<=b; len<=p; end endmodule

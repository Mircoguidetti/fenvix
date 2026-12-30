module lzpack(input clk, input [15:0][15:0] d, output logic [255:0] q, output logic [8:0] len);
 logic [255:0] b; logic [8:0] p; always_comb begin b='0; p='0; for (int i=0;i<16;i++) begin if (d[i][15:8]==0) begin b[p +: 8] = d[i][7:0]; p = p + 8; end else begin b[p +: 16] = d[i]; p = p+16; end end end always_ff @(posedge clk) begin q<=b; len<=p; end endmodule

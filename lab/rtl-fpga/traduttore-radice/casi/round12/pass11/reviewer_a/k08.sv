module k08(input clk, input [511:0] d, input [31:0] ci, output logic [31:0] co);
 logic [31:0] c; always_comb begin c = ci; for (int i=511;i>=0;i--) c = {c[30:0],1'b0} ^ ((c[31]^d[i]) ? 32'h04C11DB7 : 0); end
 always_ff @(posedge clk) co <= c;
endmodule

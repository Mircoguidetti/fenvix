module ll_crc(input clk, input [127:0] d, output logic [31:0] c);
  always_ff @(posedge clk) begin automatic logic [31:0] t = c; for (int i = 127; i >= 0; i--) t = {t[30:0], 1'b0} ^ ((t[31] ^ d[i]) ? 32'h04c1_1db7 : 32'h0); c <= t; end
endmodule

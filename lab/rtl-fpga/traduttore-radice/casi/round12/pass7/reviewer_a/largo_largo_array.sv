module t(input clk, input [71:0] d, input s, output [71:0] y);
 logic [71:0] r [2]; assign y = r[1] ^ r[0]; 
 always_ff @(posedge clk) begin for (int i=0;i<72;i++) r[1][i] <= s ? d[i] : r[1][71-i] ^ d[i]; r[0] <= d; end
endmodule

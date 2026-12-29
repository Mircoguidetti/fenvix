module t(input clk, input a, output y); logic [7:0] s; integer i; always @(posedge clk) begin for (i=7;i>0;i=i-1) s[i] = s[i-1]; s[0] = a; end assign y = s[7]; endmodule

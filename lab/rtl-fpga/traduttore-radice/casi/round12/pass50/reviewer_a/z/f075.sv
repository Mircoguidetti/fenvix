module t(input clk, input [7:0] a, output logic [7:0] y);
 integer n; always @* begin for (n=0;n<8;n=n+1) if (a[n]) y = n; end
endmodule

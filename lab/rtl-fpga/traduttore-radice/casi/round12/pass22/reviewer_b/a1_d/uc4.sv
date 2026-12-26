module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=9; case (a) inside [1:3]: y=1; [2:5]: y=2; 4'b1??0: y=3; endcase end
always_comb begin e=9; if (a>=1&&a<=3) e=1; else if (a>=2&&a<=5) e=2; else if (a[3]&&!a[0]) e=3; end
endmodule

module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=0; unique if (|(~a[1:0])) y=1; else if (a[1:0]==0) y=2; else y=3; end
always_comb begin e=0; if (|(~a[1:0])) e=1; else if (a[1:0]==0) e=2; else e=3; end
endmodule

module t(input clk, input [3:0] a, input b, output logic [3:0] y, e);
always_comb begin y=0; unique if (a[1]) y=1; else begin if (b) y=2; else y=3; end end
always_comb begin e=0; if (a[1]) e=1; else begin if (b) e=2; else e=3; end end
endmodule

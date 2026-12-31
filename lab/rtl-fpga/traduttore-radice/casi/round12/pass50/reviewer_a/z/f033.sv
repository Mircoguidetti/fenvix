module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb unique0 if (a[0]) y=1; else if (a[1]) y=2; else y = a;
endmodule

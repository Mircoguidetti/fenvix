module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=0; unique case (1'b1) a[0]: y=1; a[1]: y=2; a[2]: y=3; endcase end
always_comb begin e=0; if (a[0]) e=1; else if (a[1]) e=2; else if (a[2]) e=3; end
endmodule

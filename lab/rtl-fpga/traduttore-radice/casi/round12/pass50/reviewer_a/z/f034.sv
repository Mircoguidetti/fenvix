module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb priority case (1'b1) a[0]: y=1; a[1]: y=2; default: y=a; endcase
endmodule

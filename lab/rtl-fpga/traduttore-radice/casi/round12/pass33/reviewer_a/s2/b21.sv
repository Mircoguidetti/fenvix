module t(input clk, input [5:0] a, output logic [3:0] y); always_comb casex (a) 6'b1xx0z1: y = 1; 6'b0?1?0?: y = a[2] ? a[3] ? 5 : 6 : 7; default: y = a[3:0]; endcase endmodule

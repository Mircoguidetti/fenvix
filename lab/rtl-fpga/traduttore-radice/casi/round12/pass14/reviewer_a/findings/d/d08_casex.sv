module t(input clk, input [3:0] d, output logic [3:0] o); always_comb casex (d) 4'b1xx0: o=1; 4'bx1x1: o=2; 4'b00zz: o=3; default: o=4; endcase endmodule

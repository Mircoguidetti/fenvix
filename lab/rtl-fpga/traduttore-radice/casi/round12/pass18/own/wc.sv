module wc(input clk, input [2:0] i, input [4:0] d, output logic m1, m2);
 always_comb begin casez (d[1:0]) (i == 7 ? 2'b?0 : d[3:2]): m1 = 1; default: m1 = 0; endcase
 casez (i[0] ? 2'b1? : d[1:0]) d[3:2]: m2 = 1; default: m2 = 0; endcase end
endmodule

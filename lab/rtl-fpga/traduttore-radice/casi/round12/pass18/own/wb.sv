module wb(input clk, input [2:0] i, input [4:0] d, output logic m1, m2, m3, m4);
 always_comb begin casez (2'b10) (i == 7 ? 2'b?0 : i == 0 ? 2'bz0 : d[1:0]): m1 = 1; default: m1 = 0; endcase
 case ({d[1:0]}) inside (i == 7 ? 2'b?0 : d[3:2]): m2 = 1; default: m2 = 0; endcase
 case (1'b1) (i[0] ? (d[2:0] inside {[3'd1 : 3'd3]}) : d[4]): m3 = 1; default: m3 = 0; endcase
 case (d[2:0]) inside [(i[0] ? 3'd1 : 3'd4) : (i[0] ? 3'd3 : 3'd5)]: m4 = 1; default: m4 = 0; endcase end
endmodule

module t(input logic [7:0] a, output logic [6:0] s); always_comb unique casez (a) 8'b0000_???1: s = 7'h1; 8'b0000_??10: s = 7'h2; 8'h?A, 8'h?B: s = 7'h3; default: s = '0; endcase endmodule

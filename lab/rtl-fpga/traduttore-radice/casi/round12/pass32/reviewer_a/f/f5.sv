// f5 full case twice, bits read in the middle
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always_comb begin case (op) 0, 1: s[3:0] = a[3:0]; 2, 3: s[3:0] = b[3:0]; endcase case (op[0]) 0: s[7:4] = s[3:0] ^ 4'd5; 1: s[7:4] = s[2:0]; endcase y = s; end endmodule

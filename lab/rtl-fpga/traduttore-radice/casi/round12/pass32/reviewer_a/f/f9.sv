// f9 variable index
module t(input clk, input [1:0] op, input [2:0] k, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always_comb begin case (op) 0: s = a; 1: s = b; 2: s = a ^ b; 3: s = 8'h55; endcase s[k] = ~s[k]; y = s; end endmodule

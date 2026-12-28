// f7 bit by bit in a loop
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always_comb begin for (int i = 0; i < 8; i++) begin case (op) 0: s[i] = a[i]; 1: s[i] = b[i]; 2: s[i] = a[7-i]; 3: s[i] = i ? s[i-1] : 1'b1; endcase end y = s; end endmodule

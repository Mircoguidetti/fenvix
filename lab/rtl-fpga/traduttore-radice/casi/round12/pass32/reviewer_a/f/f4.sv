// f4 not full, read in the case itself
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always @* begin case (op) 0: s[3:0] = a[3:0]; 1: s[3:0] = s[3:0] ^ b[3:0]; 2: s[3:0] = a[7:4]; 3: s[3:0] = 1; endcase s[7:4] = 0; y = s; end endmodule

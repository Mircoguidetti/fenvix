// f3 not full: a latch, read back in part
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always_comb begin case (op) 0: s[3:0] = a[3:0]; 1: s[3:0] = b[3:0]; 2: s[3:0] = a[7:4]; endcase s[7:4] = s[3:0] + 1; y = s; end endmodule

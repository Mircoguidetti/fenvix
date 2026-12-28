// f1 full case on a struct field, read back
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); typedef struct packed {logic [3:0] h, l;} st; st s; always_comb begin case (op) 0: s.h = a[3:0]; 1: s.h = b[3:0]; 2: s.h = a[7:4]; 3: s.h = 4'd9; endcase s.l = s.h + 1; y = s; end endmodule

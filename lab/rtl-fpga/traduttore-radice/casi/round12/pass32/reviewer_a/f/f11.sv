// f11 wide struct
module t(input clk, input [1:0] op, input [99:0] a, b, output logic [99:0] y); typedef struct packed {logic [49:0] h; logic [49:0] l;} st; st s; always_comb begin case (op) 0: s.h = a[49:0]; 1: s.h = b[49:0]; 2: s.h = a[99:50]; 3: s.h = '1; endcase s.l = s.h[49:1]; y = s; end endmodule

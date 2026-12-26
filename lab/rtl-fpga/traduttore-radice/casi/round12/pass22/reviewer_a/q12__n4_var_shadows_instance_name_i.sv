// n4 var shadows instance name in inner
module sub(output [7:0] x); assign x = 5; endmodule
module t(input [7:0] a, output logic [7:0] g, h); wire [7:0] q; sub s(q); typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; always_comb begin s_t s; s = a; g = s.x; end assign h = a[7:4]; endmodule

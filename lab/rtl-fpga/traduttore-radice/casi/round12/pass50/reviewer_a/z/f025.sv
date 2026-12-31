module t(input clk, input [7:0] a, output logic [7:0] y);
 struct {logic [3:0] h; logic [3:0] l;} s; always_comb begin s.h = a[3:0]; s.l = a[7:4]; end assign y = {s.h, s.l};
endmodule

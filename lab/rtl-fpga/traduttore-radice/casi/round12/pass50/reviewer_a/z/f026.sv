module t(input clk, input [7:0] a, output logic [7:0] y);
 struct {logic [3:0] h; logic [3:0] l;} s, r; always_comb begin s = '{a[3:0], a[7:4]}; r = s; end assign y = {r.h, r.l};
endmodule

module t(input clk, input [7:0] a, output logic [7:0] y);
 typedef enum logic [2:0] {A=1,B=3,C=6} e; e x; always_comb begin x = e'(a[2:0]); y = 8'(x.num()) + 8'(x.next()); end
endmodule

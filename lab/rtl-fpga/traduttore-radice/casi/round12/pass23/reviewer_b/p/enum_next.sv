module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {A=1,B=3,C=6} e; e s; always_comb s = e'(i); assign y = s.next(); assign r = i==1?3:i==3?6:i==6?1:0;

endmodule

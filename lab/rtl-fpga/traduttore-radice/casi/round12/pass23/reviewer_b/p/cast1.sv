module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {A=1,B=3} e; e s; always_comb begin s=A; if ($cast(s,int'(i))) y=s; else y=8+s; end assign r=(i==1||i==3)?i:9;

endmodule

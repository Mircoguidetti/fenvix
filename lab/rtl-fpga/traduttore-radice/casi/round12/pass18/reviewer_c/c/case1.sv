module t(input clk, input [2:0] a, b, output logic [3:0] x, y); always_comb begin case (1'b1) a[0]: x=1; a[1]&b[0]: x=2; b>a: x=3; default: x=0; endcase x[3] = b[2];
 case (1) a[0]: y=1; a[2:1]: y=2; b: y=3; default: y=0; endcase end endmodule

module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {A=1,B=3,C=6} e; function automatic e f(e x); return x.next(); endfunction localparam e K=f(B); assign y=K; assign r=6;

endmodule

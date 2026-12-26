module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic signed [2:0] {A=-1,B=1} e; e s; assign s=e'(i); assign y={s<B,s==A,s>0}; assign r={i[2]|i==0,i==7,!i[2]&i!=0};

endmodule

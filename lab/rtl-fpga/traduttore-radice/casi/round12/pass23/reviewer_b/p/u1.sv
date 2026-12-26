module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [3:0] {A,B[4],C} e; e s; assign s=e'(a[3:0]); assign y={s inside {B0,[B2:B3]},s==C}; assign r={a[3:0]==1||a[3:0]==3||a[3:0]==4,a[3:0]==5};

endmodule

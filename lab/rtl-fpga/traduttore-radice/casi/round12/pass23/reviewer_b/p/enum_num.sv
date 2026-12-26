module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {A=1,B=3,C=6} e; e s; assign s=B; assign y={s.num(),s.first(),s.last()}; assign r={32'd3,3'd1,3'd6};

endmodule

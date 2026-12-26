module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {A=1,B=3,C=6} e; localparam e K=e'(3); localparam N=K.next(); localparam M=K.num(); assign y={8'(N),8'(M)}; assign r={8'd6,8'd3};

endmodule

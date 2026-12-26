module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam N=3; generate if (1) begin: G localparam M=N+1; localparam N=7; assign y=M; end endgenerate assign r=4;

endmodule

module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam A=3; if(1) begin: G assign y=A; typedef enum logic [2:0] {A=7,B=1} e; e z; assign z=B; end assign r=3;

endmodule

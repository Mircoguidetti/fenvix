module mm(output [31:0] o); localparam T=5; assign o=T; endmodule
module mz(output [31:0] o); if(1) begin: G mm u(o); localparam T=9; end endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
mz u(y[31:0]); assign y[63:32]=0; assign r=5;

endmodule

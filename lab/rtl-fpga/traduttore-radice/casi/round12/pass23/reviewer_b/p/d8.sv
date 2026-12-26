module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] P=4'b1???; function automatic int f(input logic [3:0] x); case(x) inside P: return 3; default: return 1; endcase endfunction localparam K=f(9); assign y=K; assign r=3;

endmodule

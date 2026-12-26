module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic longint f(input int x); return longint'(x)*x; endfunction localparam longint K=f(100000); assign y=K; assign r=64'd10000000000;

endmodule

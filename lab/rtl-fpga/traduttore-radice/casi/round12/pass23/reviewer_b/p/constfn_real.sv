module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int cyc(int hz, real ns); return $rtoi(ns*hz/1.0e9+0.5); endfunction localparam C=cyc(50000000,333.0); localparam int D=1_000_000_000/50000000; assign y={16'(C),16'(D)}; assign r={16'd17,16'd20};

endmodule

module t(input clk, input [2:0] d, output logic [2:0] q [3]); wire [2:0] c; assign c = {clk, ~clk, clk}; for (genvar i=0;i<3;i++) always_ff @(posedge c[i]) q[i] <= d + (i ? q[i-1] : 0); endmodule

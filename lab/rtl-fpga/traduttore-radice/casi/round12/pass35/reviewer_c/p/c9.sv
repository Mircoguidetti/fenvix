module t(input clk, input [3:0] a, output logic [3:0] y); wire [3:0] c; assign c = {4{clk}} & a; genvar i; for (i=0;i<4;i++) always @(posedge c[i]) y[i] <= ~y[i]; endmodule

module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam k=5; genvar g; for(g=0;g<2;g++) begin: L logic [7:0] m; assign m=k; localparam k=g; assign y[g*8+:8]=m; end assign y[63:16]=0; assign r=16'h0505;

endmodule

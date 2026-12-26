module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam int P=32'h12345678; localparam [0:15] Q=16'h1234; genvar g; generate for(g=0;g<4;g++) begin assign y[g*4+:4]=P[g*4+:4]; assign r[g*4+:4]=4'(32'h12345678>>(4*g)); assign y[16+g]=Q[g]; assign r[16+g]=1'(16'h1234>>(15-g)); end endgenerate assign y[63:20]=0; assign r[63:20]=0;

endmodule

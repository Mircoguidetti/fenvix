module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [7:0] P=8'b1???_0001; assign y={a==?P,a inside {P,8'h22}}; always_comb begin r[63:2]=0; r[1]=a[7]&&a[3:0]==1; r[0]=r[1]||a==8'h22; end

endmodule

module m7(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h85; for (genvar g=0; g<8; g++) begin localparam int K = (P[g+:2]==2'd1) ? 1 : 0; assign o[g]=a[g]^K[0]; end
endmodule

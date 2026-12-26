// localparam [7:0] P = 8'h75; for (genvar g=0; g<8; g++) begin localparam int K = P[g+:2] == 2'b10 ? 1 : P[g+:2] == 2'b01 ? 2 : 0; assign o[g] = a[g] ^ K[0]; end
module u6(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h75; for (genvar g=0; g<8; g++) begin localparam int K = P[g+:2] == 2'b10 ? 1 : P[g+:2] == 2'b01 ? 2 : 0; assign o[g] = a[g] ^ K[0]; end
endmodule

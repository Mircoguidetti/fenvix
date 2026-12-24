module t(input clk, input [1:0] ad, input [3:0] be, input [31:0] d, output [31:0] q);
 logic [3:0][3:0][7:0] regs; assign q = regs[ad];
 for (genvar g=0; g<4; g++) always_ff @(posedge clk) if (be[g]) regs[ad][g] <= d[g*8 +: 8];
endmodule

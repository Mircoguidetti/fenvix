module g3(input clk, input [1:0] ad, a2, input [3:0] be, input [31:0] d, output [31:0] q, output [127:0] all);
 logic [3:0][3:0][7:0] regs; assign q = regs[a2]; assign all=regs;
 for (genvar g=0; g<4; g++) always @(posedge clk) if (be[g]) regs[ad][g] = d[g*8 +: 8];
endmodule

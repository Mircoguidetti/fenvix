module g2(input clk, input rst, input [1:0] ad, a2, input [3:0] be, input [31:0] d, output [31:0] q, output [127:0] all);
 logic [3:0][3:0][7:0] regs; assign q = regs[a2]; assign all=regs;
 always_ff @(posedge clk) begin regs[ad][0] <= d[7:0]; regs[a2][1] <= d[8+:8]; end
 always_ff @(posedge clk) begin regs[ad][2] <= d[7:0]; regs[ad][1] <= d[24+:8]; end
endmodule

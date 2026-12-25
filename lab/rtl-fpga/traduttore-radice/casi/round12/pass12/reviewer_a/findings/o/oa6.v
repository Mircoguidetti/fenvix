module oa6(input clk, rst, input [7:0] op, a, b, output reg [7:0] r, output reg [3:0] flags);
 `define ADD 4'h0
 reg [8:0] t; reg [7:0] regs [0:3]; reg c, z; integer j;
 always @(posedge clk) begin if (rst) begin for (j=0;j<4;j=j+1) regs[j] = 0; c = 0; end else begin casez (op[7:4]) `ADD: t = regs[op[3:2]] + regs[op[1:0]]; 4'b0001: t = {1'b0, regs[op[3:2]]} - regs[op[1:0]] - c; 4'b001?: t = {1'b0, a}; 4'b01??: t = {regs[op[3:2]], c}; default: t = {1'b0, regs[op[1:0]] & b}; endcase regs[op[3:2]] = t[7:0]; c = t[8]; end z = (t[7:0] == 0); r <= regs[op[1:0]]; flags <= {c, z, ^t, 1'b1}; end
endmodule

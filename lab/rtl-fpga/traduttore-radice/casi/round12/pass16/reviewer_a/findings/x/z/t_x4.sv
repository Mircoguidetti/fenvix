package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_x4(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= (a == 4'b1x00) | a[0]; endmodule

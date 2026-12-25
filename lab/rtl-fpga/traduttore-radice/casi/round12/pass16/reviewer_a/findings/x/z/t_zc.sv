package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_zc(input clk, input a, output logic o); always_ff @(posedge clk) if (a !== 1'bz && a !== 1'bx) o <= a; endmodule

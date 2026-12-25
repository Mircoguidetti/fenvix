package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_zb(input clk, input a, output o); function isz(input x); isz = x === 1'bz; endfunction assign o = isz(a); endmodule

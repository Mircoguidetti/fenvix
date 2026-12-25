package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z7(input clk, input [3:0] a, output o); assign o = a ==? 4'b1zz0; endmodule

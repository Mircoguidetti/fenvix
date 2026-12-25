package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z1(input clk, input a, output o); localparam Z = 1'bz; assign o = a === Z; endmodule

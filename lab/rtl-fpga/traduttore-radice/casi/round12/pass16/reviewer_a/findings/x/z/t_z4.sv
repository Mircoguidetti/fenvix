package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z4(input clk, input a, en, output p, o); pad u(.a, .en, .y(p)); chk v(.y(a), .r(o)); endmodule

module bufo(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z4(input clk, input a, en, output p, o); wire y; bufo u(.a, .en, .y(y)); assign p = y; chk v(.y(a), .r(o)); endmodule

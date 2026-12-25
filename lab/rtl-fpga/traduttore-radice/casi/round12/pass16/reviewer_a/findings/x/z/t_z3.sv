package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z3(input clk, input a, output logic o); always_comb case (a) 1'bz: o = 1; default: o = 0; endcase endmodule

package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_zd(input clk, input a, output logic o); always_ff @(posedge clk) o <= {a, 1'b1} === {1'bz, 1'b1}; endmodule

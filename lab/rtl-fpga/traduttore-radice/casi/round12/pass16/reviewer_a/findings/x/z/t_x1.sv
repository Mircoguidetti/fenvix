package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_x1(input clk, input [3:0] a, output logic o); localparam X = 4'b1x0x; always_ff @(posedge clk) o <= a == X; endmodule

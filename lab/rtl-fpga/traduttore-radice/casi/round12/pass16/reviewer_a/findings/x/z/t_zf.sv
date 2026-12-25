package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
assign o = a === `HIZ; endmodule
module t_zf(input clk, input a, b, output logic o); wire w = a; always_ff @(posedge clk) o <= (w === 1'bz) ? b : w; endmodule

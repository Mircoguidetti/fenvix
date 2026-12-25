package zp; localparam logic HZ = 1'bz; endpackage
module pad(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module chk(input y, output r); assign r = y === 1'bz; endmodule
module t_z1(input clk, input a, output o); localparam Z = 1'bz; assign o = a === Z; endmodule
module t_z2(input clk, input a, output o); assign o = a === zp::HZ; endmodule
module t_z3(input clk, input a, output logic o); always_comb case (a) 1'bz: o = 1; default: o = 0; endcase endmodule
module t_z4(input clk, input a, en, output p, o); pad u(.a, .en, .y(p)); chk v(.y(a), .r(o)); endmodule
module t_z5(input clk, input [3:0] a, output o); assign o = a === 'z; endmodule
module t_z6(input clk, input [3:0] a, output o); assign o = a inside {4'bzzzz}; endmodule
module t_z7(input clk, input [3:0] a, output o); assign o = a ==? 4'b1zz0; endmodule
module t_z8(input clk, input [3:0] a, output o); assign o = a == 4'bzzzz; endmodule
module t_z9(input clk, input [3:0] a, output o); assign o = $countbits(a, 1'bz) != 0; endmodule
module t_za(input clk, input [3:0] a, output o); `define HIZ 4'bz
assign o = a === `HIZ; endmodule
module t_zb(input clk, input a, output o); function isz(input x); isz = x === 1'bz; endfunction assign o = isz(a); endmodule
module t_zc(input clk, input a, output logic o); always_ff @(posedge clk) if (a !== 1'bz && a !== 1'bx) o <= a; endmodule
module t_zd(input clk, input a, output logic o); always_ff @(posedge clk) o <= {a, 1'b1} === {1'bz, 1'b1}; endmodule
module t_ze(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a[2] === 1'bz; endmodule
module t_zf(input clk, input a, b, output logic o); wire w = a; always_ff @(posedge clk) o <= (w === 1'bz) ? b : w; endmodule
module t_x1(input clk, input [3:0] a, output logic o); localparam X = 4'b1x0x; always_ff @(posedge clk) o <= a == X; endmodule
module t_x2(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a < 4'b1xxx; endmodule
module t_x3(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) if (a & 4'bx000) o <= 1; else o <= 0; endmodule
module t_x4(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= (a == 4'b1x00) | a[0]; endmodule
module t_x5(input clk, input a, output logic o); always_ff @(posedge clk) o <= a === 1'bx ? 1'b1 : a; endmodule

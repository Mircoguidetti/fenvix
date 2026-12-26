module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_nar1(input clk, input a, output [79:0] o); localparam [7:0] K = 8'd200; c #(.P(K + 8'd100)) u0(o[15:0]); c #(K << 2) u1(o[31:16]); c #({K} + 8'd100) u2(o[47:32]); c #(.P(a0::Q * 8'd2)) u3(o[63:48]); c #(-8'sd1 - 8'sd1) u4(o[79:64]); endmodule
package a0; localparam logic [7:0] Q = 8'd130; endpackage

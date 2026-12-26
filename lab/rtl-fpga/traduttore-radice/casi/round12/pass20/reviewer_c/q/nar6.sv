module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_nar6(input clk, input a, output [47:0] o); localparam [7:0] K = 200; c #(.P(K > 3 ? K + 8'd100 : 8'd0)) u0(o[15:0]); c #(.P((K + 8'd100) >> 1)) u1(o[31:16]); c #(.P(K + 8'd100 > 8'd50 ? 16'd7 : 16'd8)) u2(o[47:32]); endmodule

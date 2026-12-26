module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module gt #(parameter WIDE = 0)(input clk, input [7:0] x, output [15:0] o, output [15:0] p); localparam logic [7:0] LEN = 200;
 if (WIDE) begin : g_wide localparam logic [15:0] LEN = 1000; c #(.P(LEN + 1)) u(p); end else begin : g_small localparam logic [15:0] LEN = 100; c #(.P(LEN + 1)) u(p); end
 c #(.P(LEN + LEN)) u(o); endmodule
module gate #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = a & {4{EN}}; endmodule
module gu(input clk, input [3:0] x, output [3:0] o); localparam logic ON = 1; if (1) begin : g localparam int ON = 1; end gate #(.EN(ON)) u(x, o); endmodule

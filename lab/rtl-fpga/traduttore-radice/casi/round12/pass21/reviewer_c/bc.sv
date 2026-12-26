// typed parameter given a negative number whose bits are those of the default
module c #(parameter int P = 255)(output [31:0] o); assign o = P; endmodule
module kx(input clk, output [31:0] o); localparam logic signed [7:0] OFF = -1; c #(.P(OFF)) k(o); endmodule
module ky(input clk, output [31:0] o); c #(.P(-8'sd1)) k(o); endmodule
module d #(parameter logic [7:0] INIT = 15)(output [7:0] o); assign o = INIT; endmodule
module kz(input clk, output [7:0] o); d #(.INIT(-4'sd1)) k(o); endmodule

module _s(input clk, input logic e = 1'b1, output logic o); assign o = e; endmodule
module _s8(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] o); assign o = e; endmodule
module _r8(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] o); always_ff @(posedge clk) o <= e; endmodule




module _m(input clk, input logic [7:0] e = 8'h11, output logic [7:0] o); _s8 s(clk, e, o); endmodule



module b8(input clk, input [7:0] d, output logic [15:0] o); for (genvar g = 0; g < 2; g++) begin : gg logic [7:0] q; always_ff @(posedge clk) q <= d + g; _s8 s(clk, q, o[8*g +: 8]); end endmodule
interface _if(input clk, input logic [7:0] e = 8'h3C); logic [7:0] z; assign z = e; endinterface

module _p #(parameter V = 7)(input clk, input logic [7:0] e = V, output logic [7:0] o); assign o = e + V; endmodule



module _c(input clk, input logic c = 1'b1, input d, output logic o); always_ff @(posedge c) o <= ~o; endmodule

module _n(input clk, input logic c = 1'b1, input d, output logic o); always_ff @(posedge clk or negedge c) if (!c) o <= 1; else o <= d; endmodule

module _b(input clk, input logic [7:0] e = 8'hA5, output logic [7:0] z); assign z = e; endmodule
module _t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] q; always_ff @(posedge clk) q <= d; assign o = q; endmodule
bind _t _b bb(clk, q, );



module _w(input clk, input wire [7:0] e = 8'hA5, output logic [7:0] o); assign o = e; endmodule

typedef struct packed {logic [3:0] a, b;} pt;
module _st(input clk, input pt e = '{a: 5, b: 6}, output logic [7:0] o); assign o = e; endmodule

module _ar(input clk, input logic [7:0] e [2] = '{5, 6}, output logic [7:0] o); assign o = e[0] ^ e[1]; endmodule






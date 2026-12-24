//C clk=2
package pv; logic [3:0] g; function automatic logic [3:0] nx(logic [3:0] x, logic [3:0] k = 4'd3); return x + k; endfunction endpackage
module q_pkgvar(input clk, input [3:0] a, output [3:0] y, output reg [3:0] z); always @(posedge clk) pv::g <= pv::nx(a); assign y = pv::g; always @(posedge clk) z <= pv::nx(.x(pv::g), .k(a)); endmodule

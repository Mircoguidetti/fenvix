// interface array + modport + generate, function in interface
interface bus_if #(parameter W = 8)(input logic clk); logic [W-1:0] d; logic v, r; function automatic logic fire(); return v & r; endfunction modport m(output d, v, input r); modport s(input d, v, output r, import fire); endinterface
module prod #(parameter int ID = 0)(input clk, rst_n, input [7:0] x, bus_if.m b); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b.d <= '0; b.v <= 0; end else if (b.r || !b.v) begin b.d <= x + 8'(ID); b.v <= x[ID]; end endmodule
module cons(input clk, rst_n, input st, bus_if.s b, output logic [7:0] acc); assign b.r = !st; always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= 0; else if (b.fire()) acc <= acc + b.d; endmodule
module a1(input clk, rst_n, input [7:0] x, input [3:0] st, output [7:0] o [4]);
bus_if #(8) b [4] (.clk);
for (genvar i = 0; i < 4; i++) begin : g prod #(i) p(.clk, .rst_n, .x, .b(b[i])); cons c(.clk, .rst_n, .st(st[i]), .b(b[i]), .acc(o[i])); end
endmodule

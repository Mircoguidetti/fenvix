interface bus #(parameter W=8)(input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); function automatic logic fire(); return v & r; endfunction endinterface
module prod(bus.m b, input clk, input [7:0] x); always_ff @(posedge clk) begin b.v <= x[0]; if (b.r || !b.v) b.d <= x; end endmodule
module cons(bus.s b, input clk, output logic [7:0] y, input go); assign b.r = go; always_ff @(posedge clk) if (b.v && b.r) y <= b.d; endmodule
module f3(input clk, input [7:0] x, input [2:0] go, output [7:0] y [3], output [2:0] f); bus b[3](clk); for (genvar i=0;i<3;i++) begin : g prod p(b[i],clk,x^8'(i)); cons c(.b(b[i].s),.clk,.y(y[i]),.go(go[i])); assign f[i]=b[i].fire(); end endmodule

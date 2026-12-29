interface bus #(W=8)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d,v, input r, clk); modport s(input d,v,clk, output r); endinterface
module src(bus.m b, input [7:0] i, input g); always_ff @(posedge b.clk) begin if(!b.v||b.r) begin b.v<=g; b.d<=i; end end endmodule
module dst(bus.s b, output logic [7:0] o, input h); assign b.r=h&b.v; always_ff @(posedge b.clk) if(b.v&&b.r) o<=o+b.d; endmodule
module t(input clk, input [7:0] i, input g, input h, output [7:0] o); bus b(clk); src s(b,i,g); dst u(b,o,h); endmodule

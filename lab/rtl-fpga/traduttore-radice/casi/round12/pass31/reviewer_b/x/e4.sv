interface bus #(parameter W=8)(input clk); logic [W-1:0] d = '1; logic v = 1'b0; logic r = 1'b1; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module mst(bus.m b, input clk, input [7:0] x); always_ff @(posedge clk) begin if(b.r) begin b.d<=x; b.v<=x[0]; end end endmodule
module slv(bus.s b, input clk, output logic [7:0] q); assign b.r = ~q[1]; always_ff @(posedge clk) if(b.v&b.r) q<=b.d; else q<=q>>1; endmodule
module e4(input clk, input [7:0] x, output [7:0] q, output [7:0] d, output v, r); bus b(clk); mst m(b.m,clk,x); slv s(b.s,clk,q); assign d=b.d,v=b.v,r=b.r; endmodule

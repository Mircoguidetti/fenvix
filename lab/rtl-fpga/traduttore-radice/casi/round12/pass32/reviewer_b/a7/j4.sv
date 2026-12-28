module s(input clk, input [3:0] d=4'h3, input en=1, output logic [3:0] q); logic [3:0] i0=d, i1; initial i1=d+4'(en); always_ff @(posedge clk) if(en) begin q<=i0+d; i0<=i1; i1<=q; end endmodule
module j4(input clk, input [3:0] a, output [3:0] y,z,w); s u(.clk,.q(y)); s v(.clk,.d(a),.q(z)); s x(.clk,.d(y),.en(a[0]),.q(w)); endmodule

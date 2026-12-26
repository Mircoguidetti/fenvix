interface bus #(parameter W=8)(input clk); logic [W-1:0] d; logic v,r; modport m(output d,v, input r); modport s(input d,v, output r); function logic ok(); return v&r; endfunction endinterface
module src(bus.m b, input clk, input [7:0] a); always_ff @(posedge clk) begin b.v<=a[0]; if (b.r) b.d<=a; end endmodule
module dst(bus.s b, input clk, output logic [7:0] q); assign b.r=~q[0]; always_ff @(posedge clk) if (b.v&&b.r) q<=b.d; else q<=q+1; endmodule
module t(input clk, input [7:0] a, output [7:0] y,y1, output y2);
bus b[2](clk); src s0(b[0],clk,a); src s1(b[1],clk,~a); dst d0(b[0].s,clk,y); dst d1(.b(b[1]),.clk,.q(y1)); assign y2=b[0].ok()^b[1].ok();
endmodule

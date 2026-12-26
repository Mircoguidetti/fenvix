interface bus_if #(parameter int W=8)(input logic clk); logic [W-1:0] d; logic v,r; modport m(output d,v,input r,clk); modport s(input d,v,clk,output r); function automatic logic fire(); return v&&r; endfunction endinterface
module src(bus_if.m b, input [7:0] a, input go); always_ff @(posedge b.clk) if(!b.v||b.r) begin b.v<=go; b.d<=a; end endmodule
module snk(bus_if.s b, output logic [7:0] o, output logic [3:0] n, input ok); assign b.r=ok; always_ff @(posedge b.clk) if(b.v&&b.r) begin o<=b.d; n<=n+1; end endmodule
module t_c1(input clk, input [7:0] a, input go,ok, output [7:0] o, output [3:0] n, output f); bus_if #(8) b(clk); src s(b,a,go); snk k(b.s,o,n,ok); assign f=b.fire(); endmodule
module t_c2(input clk, input [15:0] a, input [1:0] go,ok, output [15:0] o, output [7:0] n); bus_if #(8) b[1:0](clk); for(genvar i=0;i<2;i++) begin src s(b[i],a[8*i+:8],go[i]); snk k(b[i],o[8*i+:8],n[4*i+:4],ok[i]); end endmodule
module t_c3(input clk, input [15:0] a, input [1:0] go,ok, output [15:0] o, output [7:0] n); bus_if #(8) b[0:1](clk); src s[0:1](b,a,go); snk k[0:1](b,o,n,ok); endmodule

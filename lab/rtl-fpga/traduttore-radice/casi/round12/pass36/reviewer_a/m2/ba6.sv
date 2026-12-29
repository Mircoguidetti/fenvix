module sb #(parameter N=2)(input logic [N-1:0][3:0] a, output logic [N-1:0][3:0] y); assign y=~a; endmodule
module ba6(input logic clk, input logic [3:0] a[4], output logic [3:0] q[4]); logic [3:0][3:0] p,r; always_comb for (int i=0;i<4;i++) p[i]=a[i]; sb #(4) u(.a(p),.y(r)); always_ff @(posedge clk) for (int i=0;i<4;i++) q[i]<=r[i]; endmodule

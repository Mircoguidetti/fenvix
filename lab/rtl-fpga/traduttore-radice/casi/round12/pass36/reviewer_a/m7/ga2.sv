interface st(input logic clk); logic v; logic [7:0] d; endinterface
module reg2(st i, st o); always_ff @(posedge i.clk) begin o.v<=i.v; o.d<=i.d; end endmodule
module ga2(input logic clk, input logic [3:0] v, input logic [3:0][7:0] d, output logic [3:0] ov, output logic [3:0][7:0] od); st a[3:0](.clk), b[3:0](.clk); for (genvar i=0;i<4;i++) begin:p assign a[i].v=v[i], a[i].d=d[i], ov[i]=b[i].v, od[i]=b[i].d; end reg2 u[3:0](.i(a),.o(b)); endmodule

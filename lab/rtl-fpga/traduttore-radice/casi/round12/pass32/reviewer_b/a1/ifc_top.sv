interface bus_if #(parameter W=8)(input logic clk); logic v,r; logic [W-1:0] d; modport m(output v,d, input r, clk); modport s(input v,d,clk, output r); function automatic logic fire(); return v&r; endfunction endinterface
module prod(bus_if.m b, input rst, input [7:0] seed); always_ff @(posedge b.clk) if(rst) begin b.v<=0; b.d<=seed; end else if(!b.v || b.r) begin b.v<=seed[0]^b.d[0]; b.d<=b.d*5+1; end endmodule
module skid(bus_if.s i, bus_if.m o, input rst); logic [7:0] sk; logic full; assign i.r=~full; assign o.v = i.v|full; assign o.d = full?sk:i.d; always_ff @(posedge i.clk) if(rst) full<=0; else begin if(i.v&&i.r&&!o.r) begin full<=1; sk<=i.d; end else if(o.r) full<=0; end endmodule
module ifc_top(input clk,rst, input [7:0] seed, input rdy, output logic [15:0] sum, output v, output [7:0] d);
  bus_if #(8) a(clk), b(clk); prod p(.b(a), .*); skid s(.i(a),.o(b),.*); assign b.r=rdy; assign v=b.v, d=b.d; always_ff @(posedge clk) if(rst) sum<=0; else if(b.fire()) sum<=sum+16'(b.d);
endmodule

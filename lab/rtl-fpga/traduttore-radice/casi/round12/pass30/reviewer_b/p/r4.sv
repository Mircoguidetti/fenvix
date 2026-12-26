// t - clk=2
module pad(inout io, input o, oe, output i); assign io=oe?o:1'bz; assign i=io; endmodule module t(input clk, input [2:0] o, oe, output [2:0] i, output reg [2:0] r); wire b; genvar g; for(g=0;g<3;g=g+1) begin wire ok=oe[g]&&(oe&((1<<g)-1))==0; pad p(.io(b),.o(o[g]),.oe(ok),.i(i[g])); end pullup(b); always @(posedge clk) r<=i; endmodule

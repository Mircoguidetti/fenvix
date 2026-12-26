
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  task k(input [7:0] x, output [7:0] y);  if (x[7]) y=x; else begin for (int i=0;i<8;i++) for (int j=i;j<x[2:0];j++) y[i]=x[j]; end endtask task automatic m(input [7:0] x, inout [7:0] y);  if (x[7]) y=x; else begin for (int i=0;i<8;i++) for (int j=i;j<x[2:0];j++) y[i]=x[j]; end endtask reg [7:0] q=0,p=0; always @(posedge clk) k(b,q); always @(posedge clk) m(b,p); assign g=q; assign h=p;
endmodule

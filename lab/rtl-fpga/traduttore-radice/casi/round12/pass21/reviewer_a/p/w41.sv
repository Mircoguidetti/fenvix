
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  task k(input [7:0] x, output [7:0] y);  for (int i=1;i<8;i++) y[i]=y[i-1]^x[i]; y[0]=x[0]; endtask task automatic m(input [7:0] x, inout [7:0] y);  for (int i=1;i<8;i++) y[i]=y[i-1]^x[i]; y[0]=x[0]; endtask reg [7:0] q=0,p=0; always @(posedge clk) k(b,q); always @(posedge clk) m(b,p); assign g=q; assign h=p;
endmodule

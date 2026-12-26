 interface I; task k(input [7:0] x, output [7:0] y); case (x[1:0]) 0: y=x; 1: y=0; endcase endtask endinterface 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 I i(); reg [7:0] y=0; always @(posedge clk) i.k(a,y); reg [7:0] p=0; always @(posedge clk) if (a[1:0]<2) p<=a[0]?0:a; assign g=y; assign h=p;
endmodule

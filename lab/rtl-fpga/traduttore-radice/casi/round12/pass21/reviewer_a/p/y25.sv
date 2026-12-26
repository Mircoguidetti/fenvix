
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  task k(input [7:0] x, output [7:0] y);  casez (x[2:0]) 3'b1??: y=1; 3'b01?: y=2; 3'b001: y=3; endcase endtask task automatic m(input [7:0] x, inout [7:0] y);  casez (x[2:0]) 3'b1??: y=1; 3'b01?: y=2; 3'b001: y=3; endcase endtask reg [7:0] q=0,p=0; always @(posedge clk) k(b,q); always @(posedge clk) m(b,p); assign g=q; assign h=p;
endmodule

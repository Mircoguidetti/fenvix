module q4(input clk, input [4:0] b, output reg [7:0] y);
 task t(input [4:0] x, output [4:0] o);
 integer i;
 for (i=0;i<5;i=i+1) o[i] = x[4-i];
 endtask reg [4:0] w;
 always @(posedge clk) begin t(b, w);
 y <= w * 3;
 end endmodule

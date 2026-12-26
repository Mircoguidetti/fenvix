module t10(input clk, input [7:0] a, output logic [7:0] y, output [3:0] y2); integer i; always @(posedge clk) begin : b for (i=0;i<8;i=i+1) if (a[i]) disable b; end assign y2=i; assign y=0; endmodule

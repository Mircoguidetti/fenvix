module c #(parameter ID=0)(output [63:0] o); assign o=ID; endmodule
module t(input clk, output [63:0] y,e,y1,e1); genvar i; generate for(i=3;i<4;i=i+1) begin : g localparam K={i,8'h1}; assign y=K; localparam M={8'h1,i}; assign y1=M; end endgenerate assign e={32'd3,8'h1}; assign e1={8'h1,32'd3}; endmodule

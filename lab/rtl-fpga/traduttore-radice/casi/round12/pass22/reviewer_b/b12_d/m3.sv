module c #(parameter K=0)(input [63:0] a, output y,e); assign y=a==K; assign e=a=={8'hab,32'd3}; endmodule
module t #(parameter int ID=3)(input clk, input [2:0] a, output y,e,y1,e1); c #(.K({8'hab,ID})) u({21'd0,a[2],a[2],1'b0,a[2],1'b0,a[2],1'b0,a[2],a[2],30'd0,a[1:0]},y,e); localparam logic [39:0] Z={8'hab,ID}; assign y1=Z=={8'hab,32'd3}; assign e1=1; endmodule

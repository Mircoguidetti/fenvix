module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
localparam logic [3:0] W=4'd12; typedef struct packed {logic [7:0] h; logic [15:0] l;} s_t; localparam s_t S='{h:W+4'd8,l:W*4'd2}; assign y=S; assign e={8'd20,16'd24}; 
function automatic logic [15:0] mk(input [3:0] q); return q+4'd8; endfunction assign y1=mk(W); assign e1=20; localparam logic [15:0] M=mk(W); assign y2=M; assign e2=20;
s_t r; assign r='{h:a[3:0]+a[7:4],l:a[3:0]*a[7:4]}; assign y3=r; wire [7:0] h=a[3:0]+a[7:4]; wire [15:0] l=a[3:0]*a[7:4]; assign e3={h,l};
logic [7:0] ar[2]; assign ar='{a[3:0]+a[7:4],~a[3:0]}; assign y4={ar[0],ar[1]}; assign e4={h,4'hf,~a[3:0]};
endmodule

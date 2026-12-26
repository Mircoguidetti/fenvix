module t(input clk, input [7:0] a, input signed [3:0] i, output y,e, output logic [3:0] y1,e1, output [7:0] y2,e2);
logic [3:-4] f; assign f=a; assign y=f[i]; wire [3:0] k=i+4; assign e= k<8?a[k[2:0]]:0; assign y1=f[-1-:3]; assign e1=a[3:1];
logic [-1:-8] g; assign g=a; assign y2={g[-1:-4],g[-8+:4]}; assign e2={a[7:4],a[3:0]};
endmodule

module t(input clk, input [7:0] a, output reg [7:0] q);
wire [2:0] sel = 3'd5; wire [7:0] tbl [0:3]; assign tbl[0]=1; assign tbl[1]=2; assign tbl[2]=3; assign tbl[3]=4;
always_ff @(posedge clk) if (tbl[sel] == 2) q <= a; else q <= ~a;
endmodule

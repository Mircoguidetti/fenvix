module t(input clk, input [31:0] a, input [2:0] s, output logic [7:0] y,e,y1,e1,y2,e2,y3,e3);
logic [3:0][7:0] v; assign v=a; typedef logic [7:0] b_t;
assign y=b_t'(v[3:1]>>5); assign e=a[20:13]; assign y1=8'(|v ? v>>16 : v<<1); wire [31:0] z=|a?a>>16:a<<1; assign e1=z[7:0];
always_ff @(posedge clk) begin y2 <= 8'($signed(v)>>>s); e2<=a>>s; end
assign y3 = 8'(v / 7); wire [31:0] q=a/7; assign e3=q[7:0];
endmodule

// t - clk=2
module t(input clk, input [1:0] m, input [7:0] a, output [7:0] y, output v); reg [7:0] n; reg vv; always @(*) begin case(m) 0: vv=n[0]; 1: vv=a[1]; 2: vv=a[2]; 3: vv=0; endcase end always @(*) n=a+m; assign y=vv?n:0, v=vv&~n[7]; endmodule

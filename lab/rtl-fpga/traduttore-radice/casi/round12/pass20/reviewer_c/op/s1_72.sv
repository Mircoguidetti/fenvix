module c(input [7:0] x, a, output [7:0] y); assign y = x == 8'hf ? a : ~a; endmodule
module t_s1_72(input clk, input [7:0] a, b, output logic [7:0] o); wire [15:0] k = 16'hf731; wire [7:0] z = 0; wire [4:0] p = 5'd13; wire signed [7:0] mn = -8'sd128, m1 = -8'sd1; wire [7:0] ar [3]; assign ar[0]=8'h11, ar[1]=8'h22, ar[2]=8'hff; wire [3:0] ix = 3;
 typedef struct packed {logic [7:0] h; logic v;} s; s x; always_ff @(posedge clk) x <= '{h: 8'(k[p +: 5]), v: a[0]}; assign o = x.v ? x.h : 8'd9; endmodule

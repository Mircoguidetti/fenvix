module pb5(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
typedef enum int {X = -1, Y, Z} e_t; e_t e; assign e = e_t'(int'(s)); assign e1 = (e < Y) != (s < 0); wire [39:0] w = e; assign e2 = w != {{36{s[3]}}, s}; typedef enum logic signed [3:0] {K = -4'sd3, L} f_t; f_t f; assign f = f_t'(s); wire [7:0] v = f; assign e3 = v != {{4{s[3]}}, s}; assign e4 = f.next() == L && 0; assign e5 = L != -2; assign o = 0;
endmodule

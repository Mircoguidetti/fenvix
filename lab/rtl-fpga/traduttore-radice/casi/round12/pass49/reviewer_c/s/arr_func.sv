//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef logic [7:0] q_t [4]; function automatic q_t rv(input q_t x); foreach (x[i]) rv[i] = x[3 - i]; endfunction q_t i, o; assign i = '{a, b, a, b}; assign o = rv(i); assign y = o[s[1:0]]; assign z = 0;
endmodule

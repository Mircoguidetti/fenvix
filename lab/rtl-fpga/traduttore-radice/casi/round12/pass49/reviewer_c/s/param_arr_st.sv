//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef struct packed { int a; int b; } c_t; localparam c_t C [2] = '{'{1, 2}, '{3, 4}}; assign z = C[s[0]].a; assign y = 0;
endmodule

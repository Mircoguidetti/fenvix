package pk; typedef struct packed {logic [3:0] a, b;} s_t; typedef int arr_t [4]; localparam arr_t T = '{1, 2, 4, 8};
function automatic int sum(input arr_t t); sum = 0; foreach (t[i]) sum += t[i]; endfunction function automatic s_t mk(input int k); mk.a = k; mk.b = ~k; endfunction endpackage
module x2 import pk::*; (input clk, input [7:0] d, output [7:0] o, output e1); localparam int S = sum(T); localparam s_t Q = mk(5); wire [S-1:0] w = '1; assign o = d ^ Q; assign e1 = S != 15 || Q != 8'h5a; endmodule

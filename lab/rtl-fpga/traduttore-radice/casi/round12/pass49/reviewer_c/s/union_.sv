//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef union packed { logic [31:0] w; logic [3:0][7:0] b; } u; u r; always_ff @(posedge clk) if (e) r.b[s[1:0]] <= a; else if (w) r.w <= {4{b}}; assign z = r.w; assign y = r.b[t[1:0]];
endmodule

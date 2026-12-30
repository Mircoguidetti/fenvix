module t1(input clk, en, input [3:0][7:0] a, output [3:0][7:0] y); // one write past the end in each row
 for (genvar i = 0; i < 4; i++) begin : sk logic [7:0] sa [0:i]; assign y[i] = sa[i] ^ sa[0]; for (genvar k = 0; k <= i + 1; k++) begin : d always_ff @(posedge clk) if (en) sa[k] <= a[i] + 8'(k); end end endmodule
module t2(input clk, en, input [3:0][7:0] a, output [3:0][7:0] y); // only the last row
 for (genvar i = 0; i < 4; i++) begin : sk logic [7:0] sa [0:i]; assign y[i] = sa[i] ^ sa[0]; for (genvar k = 0; k <= (i == 3 ? 7 : i); k++) begin : d always_ff @(posedge clk) if (en) sa[k] <= a[i] + 8'(k); end end endmodule
module t3(input clk, en, input [3:0][7:0] a, output [3:0][7:0] y); // counting down
 for (genvar i = 3; i >= 0; i--) begin : sk logic [i:0][7:0] sa; assign y[i] = sa[i] ^ sa[0]; for (genvar k = i + 1; k >= 0; k--) begin : d always_ff @(posedge clk) if (en) sa[k] <= a[i] + 8'(k); end end endmodule
module r4 #(parameter N = 2, S = 1)(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [N]; for (genvar k = 0; k < 3; k++) always_ff @(posedge clk) m[k*S] <= a + 8'(k); assign y = m[0] ^ m[N-1]; endmodule
module t4(input clk, input [7:0] a, output [2:0][7:0] y); r4 #(3, 1) u0(clk, a, y[0]); r4 #(5, 2) u1(clk, a, y[1]); r4 #(4, 2) u2(clk, a, y[2]); endmodule
module t5(input clk, en, input [3:0][7:0] a, output logic [3:0][7:0] y); // triangle with a loop in the process
 for (genvar i = 0; i < 4; i++) begin : sk logic [7:0] sa [0:i]; assign y[i] = sa[i]; always_ff @(posedge clk) for (int k = 0; k < 4; k++) if (en) sa[k] <= a[k] + 8'(i); end endmodule
module t6(input clk, en, input [3:0][7:0] a, input [2:0] s, output logic [3:0][7:0] y);
 for (genvar i = 1; i < 4; i++) begin : sk logic [7:0] sa [0:i]; assign y[i] = sa[i]; always_ff @(posedge clk) if (en) sa[s + i] <= a[i] ^ 8'(s); end assign y[0] = 0; endmodule

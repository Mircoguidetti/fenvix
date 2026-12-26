module ga(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 4) v[n] <= a; assign y = v[a[1:0]]; endmodule
module gb(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) case (n) 0,1,2,3: v[n] <= a; default; endcase assign y = v[a[1:0]]; endmodule
module gc(input clk, input [31:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 4 && a[0]) v[n] <= a; assign y = v[a[1:0]]; endmodule
module gd(input clk, input int n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n >= 0 && n < 4 && a[0]) v[n] <= a; assign y = v[a[1:0]]; endmodule
module ge(input clk, input int n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 4 && a[0]) v[n] <= a; assign y = v[a[1:0]]; endmodule
module gf(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 5) v[n] <= a; assign y = v[a[1:0]]; endmodule
module gg(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n > 4) ; else v[n] <= a; assign y = v[a[1:0]]; endmodule
module gh(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n >= 4) ; else v[n] <= a; assign y = v[a[1:0]]; endmodule
module gi(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 3) v[n + 1] <= a; assign y = v[a[1:0]]; endmodule
module gj(input clk, input [2:0] n, input [7:0] a, output [7:0] y); logic [7:0] v [4]; always_ff @(posedge clk) if (n < 4) v[n + 1] <= a; assign y = v[a[1:0]]; endmodule

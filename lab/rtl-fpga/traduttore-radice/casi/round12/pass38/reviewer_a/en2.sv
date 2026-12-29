module f1(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam logic [15:0] D [1:3] = '{3, 0, 1}; assign o = a / D[2] + 3; endmodule
module f2(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam logic [15:0] D [1:3] = '{3, 0, 1}; assign o = (a % D[2]) ^ 16'h55; endmodule
module f3(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam logic [15:0] D [1:3] = '{0, 3, 1}; wire [15:0] n = 0; assign o = (n ** (-D[2])) + 3 + a; endmodule
module f4(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam logic [3:0] D [1:3] = '{3, 0, 1}; wire [15:0] n = 7; assign o = n / D[2] + 3; endmodule
module f5(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam logic [15:0] D [1:3] = '{1, 0, 1}; wire [15:0] n = 7; assign o = (D[2]!=0 ? 16'd1 : n / D[2]) + 3; endmodule
module f6(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam bit EN [1:3] = '{1, 0, 1}; wire [15:0] n = 0; assign o = EN[2]==1'b0 ? n / n + 3 : 16'(a); endmodule
module f7(input logic clk, input logic [7:0] a, output logic [7:0] o); localparam int AT [1:3] = '{4, 12, 0}; wire [15:0] k = 16'hffff; wire [3:0] z = 0; assign o = k[AT[2]+z +: 8] + 1; endmodule
module f8(input logic clk, input logic [7:0] a, output logic [7:0] o); localparam int AT [1:3] = '{4, 12, 0}; wire [15:0] k = 16'hffff; wire [3:0] z = 1; always_comb if (AT[2] > 8) o = k[AT[2]+z +: 8] + 1; else o=a; endmodule

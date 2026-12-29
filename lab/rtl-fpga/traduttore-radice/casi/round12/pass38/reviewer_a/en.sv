module e1(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam bit EN [1:3] = '{0, 1, 1}; wire [15:0] n = 0; assign o = EN[2] ? n / n + 3 : 16'(a); endmodule
module e2(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam bit EN [1:3] = '{0, 1, 1}; wire [15:0] n = 0; always_comb if (EN[2]) o = n / n + 3; else o = 16'(a); endmodule
module e3(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam bit EN [0:2] = '{0, 1, 1}; wire [15:0] n = 0; assign o = EN[1] ? n / n + 3 : 16'(a); endmodule
module e4(input logic clk, input logic [7:0] a, output logic [7:0] o); localparam int AT [1:3] = '{0, 12, 4}; wire [15:0] k = 16'hffff; assign o = k[AT[2] +: 8] + 1; endmodule
module e5(input logic clk, input logic [7:0] a, output logic [15:0] o); localparam int D [1:3] = '{3, 0, 1}; wire [15:0] n = 0; assign o = n / 16'(D[2]) + 3 + a; endmodule
module e6(input logic clk, input logic [7:0] a, output logic [7:0] o); localparam bit EN [1:3] = '{0, 1, 1}; wire [7:0] w = 8'd5; logic [7:0] r; always @(w) if(EN[2]) r = a; assign o=r; endmodule

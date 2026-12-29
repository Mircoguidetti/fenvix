module c1(input logic clk, input logic [63:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b ? v[a +: 4] : 4'd0; endmodule
module c2(input logic clk, input logic [63:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a < b ? v[a] : 1'b0; endmodule
module c3(input logic clk, input logic [63:0] tag, addr, input logic [31:0] d, output logic [7:0] y); logic [1:32] v; always_ff @(posedge clk) v<=d; assign y = tag == addr ? v[addr[4:0] +: 8] : 8'd0; endmodule
module c4(input logic clk, input logic [63:0] a, input logic signed [63:0] n, input logic [15:0] d, output logic [3:0] y); logic [15:0] v; always_ff @(posedge clk) v<=d; assign y = a > 5 ? v[n - 1 +: 4] : 4'd0; endmodule
module c5(input logic clk, input logic [62:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b ? v[a +: 4] : 4'd0; endmodule
module c6(input logic clk, input logic [7:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b ? v[a +: 4] : 4'd0; endmodule
module c7(input logic clk, input logic [7:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[a +: 4]; endmodule
module c8(input logic clk, input logic [31:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b ? v[a +: 4] : 4'd0; endmodule
module c9(input logic clk, input logic [39:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b ? v[a +: 4] : 4'd0; endmodule
module d1(input logic clk, input logic [39:0] a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a < 13 ? v[a +: 4] : 4'd0; endmodule
module d2(input logic clk, input logic [39:0] a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; always_comb begin y=0; if (a<13) y = v[a +: 4]; end endmodule
module d3(input logic clk, input logic [7:0] a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a < 13 ? v[a +: 4] : 4'd0; endmodule
module d4(input logic clk, input logic [7:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b+1 ? v[a - b] : 1'd0; endmodule
module d5(input logic clk, input logic [31:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a == b+4 ? v[a - b + 8'd250] : 1'd0; endmodule
module d6(input logic clk, input logic [15:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a < b ? v[4'(b - a)] : 1'd0; endmodule
module d7(input logic clk, input logic [3:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = a > b ? v[a + b] : 1'd0; endmodule

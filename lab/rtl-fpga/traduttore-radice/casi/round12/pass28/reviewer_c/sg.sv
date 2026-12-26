module n1(input clk, input signed [3:0] p, input [1:0] d, output logic [15:0][1:0] o); always_ff @(posedge clk) o[p] <= d; endmodule
module n2(input clk, input signed [3:0] p, input d, output logic [15:0] o); always_ff @(posedge clk) o[p] <= d; endmodule
module n3(input clk, input signed [2:0] p, input [7:0] d, output logic [63:0] o); always_ff @(posedge clk) o[p*8 +: 8] <= d; endmodule
module n4(input clk, input signed [2:0] p, input [7:0] d, output logic [7:0][7:0] o); always_ff @(posedge clk) o[p][3:0] <= d; endmodule
module n5(input clk, input signed [2:0] p, input [7:0] d, output logic [7:0][7:0] o); always_ff @(posedge clk) o[p - 3'sd1] <= d; endmodule
module n6(input clk, input signed [3:0] p, input [7:0] d, output logic [7:0][7:0] o); always_ff @(posedge clk) o[p] <= d; endmodule
module n7(input clk, input signed [2:0] p, input [7:0] d, output logic [63:0] o); typedef struct packed {logic [3:0] a, b;} s; s [7:0] m; always_ff @(posedge clk) m[p].a <= d; assign o = m; endmodule

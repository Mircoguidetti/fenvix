module e1(input clk, c, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) begin if (c) r[7:0] <= (-8'sd1) ** b; r[15:8] <= b; end endmodule
module e2(input clk, c, input [7:0] a, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) begin if (c) r[7:0] <= $signed(a) ** b; r[15:8] <= b; end endmodule
module e3(input clk, c, input signed [7:0] a, input signed [3:0] b, input i, output logic [15:0] r); logic [15:0] m[2]; always_ff @(posedge clk) begin if (c) m[i][7:0] <= a ** b; end assign r = m[0]; endmodule
module e4(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic [15:0] m; always_ff @(posedge clk) begin if (c) m[7:0] <= a ** b; m[15:8] <= a; end assign r = m[7:0] + 1; endmodule
module e5(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); struct packed {logic [7:0] x, y;} m; always_ff @(posedge clk) begin if (c) m.x <= a ** b; m.y <= a; end assign r = m; endmodule
module e6(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic [15:0] m; always_ff @(posedge clk) begin if (c) m[7:0] <= 8'(a ** b) + 8'd1; m[15:8] <= a; end assign r = m[7:0]; endmodule
module e7(input clk, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) r[8*g +: 8] <= a ** b; endmodule
module e8(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); assign r[7:0] = a ** b; assign r[15:8] = a; endmodule
module e9(input clk, input signed [7:0] a, input signed [3:0] b, input c, output logic [7:0] r); always_ff @(posedge clk) if (c) r <= a ** b; endmodule
module e10(input clk, c, input signed [15:0] b, output logic [15:0] r); always_ff @(posedge clk) begin if (c) r[7:0] <= (-1) ** b; r[15:8] <= b; end endmodule

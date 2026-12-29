module r0(input logic clk, input logic [3:0] i, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[i] <= d; assign y=m; endmodule
module r1(input logic clk, input logic [3:0] i, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[i<4 ? i : 4'd0] <= d; assign y=m; endmodule
module r2(input logic clk, input logic [3:0] i, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[$signed(i)<4 ? i : 4'd0] <= d; assign y=m; endmodule
module r3(input logic clk, input logic [3:0] i, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[signed'(i)<4'sd4 ? i : 4'd0] <= d; assign y=m; endmodule
module r4(input logic clk, input logic [3:0] i, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[$signed(i)<=3 ? i : 4'd0] <= d; assign y=m; endmodule
module r5(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[(i<4 || j<4) ? i : 4'd0] <= d; assign y=m; endmodule
module r6(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[!(i>=4 && j>=4) ? i : 4'd0] <= d; assign y=m; endmodule
module r7(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[2'(i)<4 ? i : 4'd0] <= d; assign y=m; endmodule
module r8(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[!(i<4) ? i-4 : 4'd0] <= d; assign y=m; endmodule
module r9(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[(i<4) == 1'b0 ? i : 4'd0] <= d; assign y=m; endmodule
module r10(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[~(i>3) ? i : 4'd0] <= d; assign y=m; endmodule
module r11(input logic clk, input logic [3:0] i, j, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[(i&4'd7)<4 ? i : 4'd0] <= d; assign y=m; endmodule
module r12(input logic clk, input logic [3:0] i, input logic [3:0] n, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[i<n ? i : 4'd0] <= d; assign y=m; endmodule
module r13(input logic clk, input logic [3:0] i, input logic [3:0] n, input logic d, output logic [3:0] y); logic [3:0] m; always_ff @(posedge clk) m[i+4'd12<4'd4 ? i : 4'd0] <= d; assign y=m; endmodule

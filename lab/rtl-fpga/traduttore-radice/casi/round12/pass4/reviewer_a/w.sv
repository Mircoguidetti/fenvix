module w1(input clk, input [3:0] d, output logic [3:0] q0, q1); wire [3:0] w = q1 + 1; always @(posedge clk) begin q1 = d; q0 = w; end endmodule
module w2(input clk, input [3:0] d, output [3:0] o0, o1); logic [3:0] q0, q1; wire [3:0] w = q1 + q1; always @(posedge clk) begin q1 = d; q0 = q1 + w; end assign o0 = q0; assign o1 = q1; endmodule
module w3(input clk, input [3:0] d, output [3:0] o0, o1); logic [3:0] q0, q1; wire [3:0] w = q1 + 1; always @(posedge clk) begin q1 = d; q0 = w; end assign o0 = q0; assign o1 = q1; endmodule
module w4(input clk, input [3:0] d, output [3:0] o0); logic [3:0] q0, q1; wire [3:0] w = ~q1; always @(posedge clk) begin q1 = d; q0 = w; end assign o0 = q0; endmodule
module w5(input clk, input [3:0] d, output [3:0] o0, o1); logic [3:0] q0, q1; wire [3:0] w = q1 + q1; logic c; always @(posedge clk) c = ~c; always @(posedge c) begin q1 = d; q0 = q1 + w; end assign o0 = q0; assign o1 = q1; endmodule
module w6(input clk, input [3:0] d, output [3:0] o0, o1); logic [3:0] q0, q1; wire [3:0] w = q1 + q1; always @(posedge clk) begin q1 = d; q0 = q1 ^ w; end assign o0 = q0; assign o1 = q1; endmodule

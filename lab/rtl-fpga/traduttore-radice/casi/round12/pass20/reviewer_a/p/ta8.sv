
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output [7:0] r); if (x) r = v; endtask reg [7:0] h; always @(posedge clk) tk(c, a, h); reg [7:0] z; always @(posedge clk) if (c) z <= a; assign o = h; assign e = z;
endmodule

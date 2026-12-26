
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input [7:0] v); reg [7:0] n; begin n = n + v; h <= n; end endtask reg [7:0] h; always @(posedge clk) if (c) tk(a); reg [7:0] z = 0; always @(posedge clk) if (c) z <= z + a; assign o = h; assign e = z;
endmodule

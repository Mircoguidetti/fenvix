module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic c2; assign c2=clk; logic [7:0] x; always @(posedge clk) x = d; always @(posedge c2) o <= x; endmodule

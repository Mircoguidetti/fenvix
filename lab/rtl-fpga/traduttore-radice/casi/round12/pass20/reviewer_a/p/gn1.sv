
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
if (1) begin : g logic [7:0] x; assign x = a; end else begin : g logic [3:0] x; assign x = a; end assign o = g.x; assign e = a;
endmodule

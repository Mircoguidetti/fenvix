
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin int n = 3; n = n + 1; x <= n; end assign o = x; assign e = x;
endmodule

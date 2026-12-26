
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin : b1 reg [7:0] t; if (c) t = a; x <= t; end logic [7:0] z, y; always_ff @(posedge clk) begin if (c) z = a; y <= z; end assign o = x; assign e = y;
endmodule

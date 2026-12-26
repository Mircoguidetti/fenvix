
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_comb begin y = 0; assert final (a < b) else y = 1; end assign o = 0; assign e = 0;
endmodule

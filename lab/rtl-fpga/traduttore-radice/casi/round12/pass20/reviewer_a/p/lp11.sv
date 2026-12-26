
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] n; always_comb begin n = 0; for (logic [3:0] i = 0; i < 4'd12 + 4'd6; i++) n++; end assign o = n; assign e = 2;
endmodule

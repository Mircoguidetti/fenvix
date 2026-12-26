
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam A = 4'd12; for (genvar i = 0; i < A + 4'd6; i++) begin : g end logic [7:0] n; always_comb begin n = 0; for (int i = 0; i < A + 4'd6; i++) n++; end assign o = n; assign e = 18;
endmodule

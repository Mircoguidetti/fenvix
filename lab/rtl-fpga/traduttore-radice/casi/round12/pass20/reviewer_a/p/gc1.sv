
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
generate for (genvar i = 0; i < 4; i++) begin : g if (i == 0) assign o[7:0] = a; else begin localparam K = i * 3; assign o[8*i +: 8] = a + K; end end endgenerate assign e = {8'(a + 9), 8'(a + 6), 8'(a + 3), a};
endmodule

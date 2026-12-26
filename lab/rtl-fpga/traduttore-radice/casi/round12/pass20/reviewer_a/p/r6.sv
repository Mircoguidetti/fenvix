
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [31:0] x; always_ff @(posedge clk) begin x <= 0; x[a[4:0] -: 4] <= 4'hf; end assign o = x; logic [31:0] z; always_ff @(posedge clk) for (int i = 0; i < 32; i++) z[i] <= i <= a[4:0] && i > a[4:0] - 4 + 0 || i <= a[4:0] && a[4:0] < 4; assign e = z;
endmodule

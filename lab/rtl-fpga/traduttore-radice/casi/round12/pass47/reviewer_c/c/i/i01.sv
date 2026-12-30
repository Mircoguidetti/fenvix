module i01 (input logic clk, input logic signed [3:0][7:0] a, input logic [3:0][7:0] w, input logic signed [15:0] bias, input logic [3:0] sh, input logic en, output logic signed [31:0] acc, output logic [7:0] q, output logic signed [15:0] m, output logic lt, output logic signed [19:0] s1, s2, s3);
  logic signed [31:0] s; integer i;
  always_comb begin s = 0; for (i = 0; i < 4; i = i + 1) s = s + $signed(a[i]) * $signed({1'b0, w[i]}); end
  always_ff @(posedge clk) begin acc <= en ? s + bias : acc; q <= ((s + bias + (32'sd1 << sh)) >>> (sh + 1)) > 255 ? 8'd255 : ((s + bias) >>> (sh + 1)) < 0 ? 8'd0 : (s + bias) >>> (sh + 1); end
  assign m = a[1] * a[2]; assign lt = a[0] < a[3];
  assign s1 = a[0] + a[1]; assign s2 = $signed(a[0]) + w[1]; assign s3 = -a[2] >>> 1;
endmodule

// saturating mac lanes with signed shifts, rounding, casts, different numeric styles
module t #(parameter L=4, SH=5)(input clk, rst, en, input signed [7:0] a[L], input signed [7:0] w[L], input [4:0] sh, input signed [15:0] bias, output logic signed [7:0] y, output logic signed [31:0] acc, output logic [7:0] uy, output sat);
  logic signed [15:0] p[L]; logic signed [17:0] s; logic v1, v2; localparam signed [31:0] MX = 127, MN = -128;
  always_ff @(posedge clk) begin v1 <= en & ~rst; v2 <= v1 & ~rst; foreach (p[i]) p[i] <= a[i]*w[i]; end
  always_comb begin s = '0; for (int i=0;i<L;i++) s += p[i]; end
  always_ff @(posedge clk) if (rst) acc <= 32'(bias) <<< SH; else if (v1) acc <= acc + s;
  wire signed [32:0] rnd = acc + ((33'sd1 <<< sh) >>> 1); wire signed [31:0] r = rnd >>> sh; assign sat = r > MX || r < MN;
  always_ff @(posedge clk) if (v2) begin y <= r > MX ? 8'sd127 : r < MN ? 8'sh80 : r[7:0]; uy <= r < 0 ? 0 : r > 255 ? 255 : r; end
endmodule

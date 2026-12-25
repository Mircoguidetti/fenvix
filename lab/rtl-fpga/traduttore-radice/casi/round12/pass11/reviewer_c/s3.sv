// a saturating divider as people write it: the same module for a small and for a large channel
module sdiv #(parameter W = 4)(input clk, input signed [W-1:0] n, d, output logic signed [31:0] q, output logic ovf);
  logic signed [31:0] nn, dd; assign nn = 32'(n) <<< (32 - W), dd = d == 0 ? 32'sd1 : 32'(d);
  always_ff @(posedge clk) begin q <= nn / dd; ovf <= nn == 32'sh80000000 && dd == -1; end
endmodule
module s3(input clk, input signed [3:0] a, b, input signed [15:0] c, e, output signed [31:0] y, z, output o1, o2);
  sdiv #(4) x(clk, a, b, y, o1); sdiv #(16) w(clk, c, e, z, o2);
endmodule

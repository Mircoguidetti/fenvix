// 64 bits, generate for: lanes of different widths
module s2(input clk, input signed [2:0] a, b, input op, input signed [19:0] c, e, output logic signed [63:0] y [2]);
  for (genvar g = 0; g < 2; g++) begin : l
    localparam W = g ? 20 : 3; logic signed [W-1:0] p, q; assign p = g ? c : a, q = g ? e : b;
    always_ff @(posedge clk) case (op) 0: y[g] <= $signed({p, {(64-W){1'b0}}}) / 64'(q); default: y[g] <= 64'(p) * 64'(q) + 64'sd7; endcase
  end
endmodule

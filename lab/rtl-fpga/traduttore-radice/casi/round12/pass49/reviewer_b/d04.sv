//C clk=2 rst_n
// quantized MAC vector with banked double buffer
module d04 #(parameter L = 8, D = 16) (input clk, rst_n, input lw, input [$clog2(D)-1:0] la, input [$clog2(L)-1:0] ll, input signed [7:0] ld, input swap, input st, input [$clog2(D):0] len, input signed [L-1:0][7:0] act, input [4:0] shf, input signed [7:0] zp, output logic signed [L-1:0][7:0] o, output logic ov, busy);
 logic signed [7:0] buf_ [2][D][L]; logic b; logic [$clog2(D):0] i; logic v0, v1, l0, l1; logic signed [L-1:0][7:0] w, ar; logic signed [L-1:0][31:0] acc;
 always_ff @(posedge clk) if (lw) buf_[~b][la][ll] <= ld;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= 0; busy <= 0; i <= 0; {v0, v1, l0, l1, ov} <= 0; end else begin if (swap & !busy) b <= ~b; if (st & !busy) begin busy <= len != 0; i <= 0; end else if (busy) begin i <= i + 1; if (i + 1 == len) busy <= 0; end
  v0 <= busy; l0 <= busy && i + 1 == len; v1 <= v0; l1 <= l0; ov <= l1; end
 for (genvar k = 0; k < L; k++) begin : ln logic signed [31:0] r, s; logic signed [15:0] p; assign p = w[k] * ar[k];
  always_ff @(posedge clk) begin w[k] <= buf_[b][i[$clog2(D)-1:0]][k]; ar[k] <= act[k]; if (st & !busy) acc[k] <= 0; else if (v0) acc[k] <= acc[k] + 32'(p);
   if (l1) o[k] <= s > 127 ? 8'sd127 : s < -128 ? -8'sd128 : s[7:0]; end
  assign r = shf == 0 ? acc[k] : (acc[k] + (32'sd1 <<< (shf - 1))) >>> shf, s = r + zp; end
endmodule

// tensor pooling unit, line buffer with memories, window from shift registers, valid ready with 3 stages and flush; avg by reciprocal multiply; generate for channels; for loops with step and downto
module h03 #(parameter CH = 2, IW = 12, KS = 3) (input logic clk, rst_n, flush, input logic iv, output logic ir, input logic signed [CH-1:0][7:0] id, input logic avg, output logic ov, input logic orr, output logic signed [CH-1:0][7:0] od);
  logic [$clog2(IW)-1:0] x; logic [1:0] ky; logic ok, v1, v2, go; assign go = iv & ir; assign ir = ~v2 | orr;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {x, ky, v1, v2} <= '0; end else if (flush) begin {x, ky} <= '0; v1 <= 0; v2 <= 0; end else begin if (ir) begin v1 <= go && x >= KS-1 && ky == KS-1; v2 <= v1; end if (go) begin if (x == IW-1) begin x <= 0; if (ky != KS-1) ky <= ky + 1; end else x <= x + 1; end end
  for (genvar c = 0; c < CH; c++) begin : ch
    logic signed [7:0] lb [KS-1][IW]; logic signed [7:0] win [KS][KS]; logic signed [11:0] s; logic signed [7:0] mxv, r; 
    always_ff @(posedge clk) if (go) begin for (int k = KS-2; k > 0; k--) lb[k][x] <= lb[k-1][x]; lb[0][x] <= id[c]; for (int k = 0; k < KS; k++) begin win[k][0] <= k == 0 ? id[c] : lb[k-1][x]; for (int j = 1; j < KS; j += 1) win[k][j] <= win[k][j-1]; end end
    always_comb begin s = 0; mxv = -128; foreach (win[k, j]) begin s += win[k][j]; if (win[k][j] > mxv) mxv = win[k][j]; end end
    always_ff @(posedge clk) if (ir) r <= avg ? 8'((s * 13'sd455 + 13'sd2048) >>> 12) : mxv; assign od[c] = r;
  end assign ov = v2;
endmodule

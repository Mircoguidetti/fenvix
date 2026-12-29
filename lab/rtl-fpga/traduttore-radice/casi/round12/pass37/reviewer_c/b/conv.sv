module conv #(parameter int IW=8, K=3) (input logic clk, rst_n, en, sof, input logic [7:0] px, input logic signed [K-1:0][K-1:0][7:0] w, input logic [4:0] sh, input logic signed [7:0] zp, output logic ov, output logic signed [7:0] o);
  logic [7:0] lb [K-1][IW]; logic [2:0] x; logic [3:0] y; logic [K-1:0][K-1:0][7:0] win; logic signed [31:0] acc, rnd; logic v1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x<='0; y<='0; end else if (sof) begin x<='0; y<='0; end else if (en) begin x <= x + 3'd1; if (&x) y <= (y==15) ? 4'd15 : y + 4'd1; end
  always_ff @(posedge clk) if (en) begin
    lb[0][x] <= px; for (int i=1;i<K-1;i++) lb[i][x] <= lb[i-1][x];
    for (int r=0;r<K;r++) begin win[r][0] <= r==0 ? px : lb[r-1][x]; for (int c=1;c<K;c++) win[r][c] <= win[r][c-1]; end
  end
  always_comb begin acc = 0; for (int r=0;r<K;r++) for (int c=0;c<K;c++) acc += $signed({1'b0, win[r][c]}) * $signed(w[r][c]); 
    rnd = (acc + (sh == 0 ? 0 : 32'sd1 <<< (sh - 1))) >>> sh; rnd += 32'(zp); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {ov, v1, o} <= '0; else begin v1 <= en && y >= K-1 && x >= K-1; ov <= v1; if (v1) o <= rnd > 127 ? 8'sd127 : rnd < -128 ? -8'sd128 : rnd[7:0]; end
endmodule

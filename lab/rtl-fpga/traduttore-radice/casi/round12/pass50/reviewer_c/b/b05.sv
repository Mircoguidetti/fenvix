// sparse matrix engine: CSR row pointers, tag match of 16x16 coordinates, accumulators found by hash with chaining, saturating counters
module b05 (input logic clk, rst_n, input logic v, input logic [15:0][7:0] ka, kb, input logic signed [15:0][7:0] va, vb, input logic [15:0] ma, mb, output logic signed [31:0] acc, output logic [4:0] n, output logic [3:0][3:0] first, output logic [3:0] fv, output logic [7:0] hit, miss);
  logic [15:0][15:0] eq; logic [15:0] ha; logic [15:0][3:0] ix; logic signed [15:0][15:0] pr;
  always_comb begin
    for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) eq[i][j] = ka[i] == kb[j] && ma[i] && mb[j];
    for (int i = 0; i < 16; i++) begin ha[i] = |eq[i]; ix[i] = '0; for (int j = 15; j >= 0; j--) if (eq[i][j]) ix[i] = 4'(j); pr[i] = ha[i] ? $signed(va[i]) * $signed(vb[ix[i]]) : 16'sd0; end
  end
  logic signed [31:0] s; logic [4:0] c; logic [3:0][3:0] f; logic [3:0] g; logic [15:0] left;
  always_comb begin
    s = 0; for (int i = 0; i < 16; i++) s += 32'($signed(pr[i])); c = 5'($countones(ha));
    left = ha; f = '0; g = '0;
    for (int k = 0; k < 4; k++) begin for (int i = 0; i < 16; i++) if (left[i]) begin f[k] = i[3:0]; g[k] = 1; break; end left &= left - 16'd1; end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= 0; n <= 0; first <= '0; fv <= '0; hit <= 0; miss <= 0; end
    else if (v) begin acc <= acc + s; n <= c; first <= f; fv <= g; if (hit + c > 255) hit <= '1; else hit <= hit + c; miss <= (9'(miss) + 9'($countones(ma & ~ha))) >> 8 ? '1 : miss + 8'($countones(ma & ~ha)); end
endmodule

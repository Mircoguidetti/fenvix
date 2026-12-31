//TOP t
// blocking in clocked, read back, lanes chosen by a table, break in loops
module t(input clk, input [2:0] s, input [1:0] k, input [15:0] d, input [7:0] hit, output logic [127:0] y, output logic [15:0] z);
  logic [127:0] r [4];
  logic [6:0] at;
  always_comb case (k) 0: at = 0; 1: at = 16; 2: at = 64; default: at = 112; endcase
  always_ff @(posedge clk) begin
    r[k][at +: 16] = d;
    for (int i = 0; i < 8; i++) if (hit[i]) begin r[i[1:0]][{i[2:0],4'd0} +: 16] = r[k][at +: 16] + 16'(i); break; end
    r[2][at +: 16] = r[k][{s,4'd0} +: 16] ^ r[2][at +: 16];
    if (s[0]) r[3][{s, 4'd0} +: 16] = r[s[1:0]][at +: 16];
    z <= r[3][at +: 16];
  end
  assign y = r[k];
endmodule

module lzc #(parameter W = 28)(input [W-1:0] x, output logic [$clog2(W+1)-1:0] n); always_comb begin n = W; for (int i = 0; i < W; i++) if (x[i]) n = W - 1 - i; end endmodule
module x2 (input clk, input [31:0] a, b, input [1:0] op, output logic [31:0] y, output logic [2:0] fl); // small floating point adder and multiplier
 logic sa, sb, ss, sw; logic [7:0] ea, eb, el; logic [23:0] ma, mb; logic [27:0] l, s, sum; logic [4:0] n; logic [7:0] dd; logic st;
 always_comb begin {sa, ea} = a[31:23]; {sb, eb} = b[31:23]; sb ^= op[0]; ma = {|ea, a[22:0]}; mb = {|eb, b[22:0]}; sw = {ea, ma} < {eb, mb}; el = sw ? eb : ea; dd = sw ? eb - ea : ea - eb; ss = sw ? sb : sa; l = {1'b0, sw ? mb : ma, 3'b0}; s = {1'b0, sw ? ma : mb, 3'b0};
  st = |(s & ~('1 << dd)); s = dd > 27 ? 28'(|s) : (s >> dd) | 28'(st); sum = sa ^ sb ? l - s : l + s; end
 lzc #(28) u(sum, n); logic [27:0] nr; logic signed [9:0] en; logic [24:0] rm; logic up;
 always_comb begin en = $signed({2'b0, el}) - $signed({5'b0, n}) + 10'sd1; nr = sum << n; up = nr[3] & (|nr[2:0] | nr[4]); rm = {1'b0, nr[27:4]} + 25'(up); if (rm[24]) begin rm >>= 1; en++; end end
 logic [47:0] pm; logic signed [9:0] ep; always_comb begin pm = ma * mb; ep = $signed({2'b0, ea}) + $signed({2'b0, eb}) - 127; if (pm[47]) ep += 1; else pm <<= 1; end
 always_ff @(posedge clk) begin fl <= '0; case (op) inside 2'b0?: if (sum == 0) y <= '0; else if (en <= 0) begin y <= {ss, 31'b0}; fl[0] <= 1; end else if (en >= 255) begin y <= {ss, 8'hff, 23'b0}; fl[1] <= 1; end else y <= {ss, en[7:0], rm[22:0]};
  default: if (!ea || !eb || ep <= 0) y <= {sa ^ b[31], 31'b0}; else if (ep >= 255) begin y <= {sa ^ b[31], 8'hff, 23'b0}; fl[2] <= 1; end else y <= {sa ^ b[31], ep[7:0], pm[46:24]}; endcase end
endmodule

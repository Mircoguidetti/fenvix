//C r03 clk=2
// error prone but legal: truncated counters in comparisons, sizes that wrap, signed/unsigned index, nested ternaries, non power of two fifo, comb with defaults and casez overlap
module r03 #(parameter D = 6)(input clk, rst_n, input p, q, input [11:0] x, input signed [5:0] k, output logic f, e, output logic [11:0] o, output logic signed [6:0] dl, output logic [11:0] sm, output logic [3:0] lv, output logic [2:0] zz, output logic [5:0] w);
  logic [11:0] m [0:D-1]; logic [2:0] wp, rp; logic wf, rf; wire [2:0] wn = wp == D-1 ? 3'd0 : wp + 3'd1, rn = rp == D-1 ? 3'd0 : rp + 3'd1; assign e = wp == rp && wf == rf, f = wp == rp && wf != rf; assign lv = wf == rf ? 4'(wp) - 4'(rp) : 4'(D) + 4'(wp) - 4'(rp); assign o = m[rp];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp, wf, rf} <= '0; else begin if (p && !f) begin wp <= wn; wf <= wf ^ (wn == 0); end if (q && !e) begin rp <= rn; rf <= rf ^ (rn == 0); end end
  always_ff @(posedge clk) if (p && !f) m[wp] <= x;
  assign dl = k < 0 ? -k : k > 6'sd20 ? 6'sd20 : k; logic signed [11:0] t; always_comb begin t = signed'(x); sm = (t < -12'sd1024) ? -12'sd1024 : (t > 12'sd1023) ? 12'sd1023 : t; end
  always_comb begin zz = '0; casez ({x[3:0], p}) 5'b1???1: zz = 1; 5'b?1??0: zz = 2; 5'b??1??: zz = 3; 5'b00001: zz = 4; default: zz = x[2:0]; endcase end
  always_comb begin w = '0; for (int i = 0; i < 6; i++) w[i] = (x[i +: 3] == 3'(i)) ^ (k > i) ^ (6'(i) < k); end
endmodule

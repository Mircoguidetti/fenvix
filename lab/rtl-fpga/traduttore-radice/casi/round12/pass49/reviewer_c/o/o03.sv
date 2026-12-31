//C o03 clk=2
// attention-like: Q·K dot, max-subtract, shift-based softmax, KV cache ring memory with bypass, rotary by CORDIC-less table; signed packed arrays through functions returning arrays
package at; localparam int H = 4, W = 8; typedef logic signed [H-1:0][W-1:0] v_t; typedef logic signed [2*W+1:0] s_t; typedef s_t [3:0] sv_t;
 function automatic s_t dot(input v_t a, b); dot = '0; for (int i = 0; i < H; i++) dot += s_t'($signed(a[i])) * $signed(b[i]); endfunction
 function automatic v_t rot(input v_t a, input logic [1:0] p); for (int i = 0; i < H; i += 2) case (p) 0: {rot[i+1], rot[i]} = {a[i+1], a[i]}; 1: {rot[i+1], rot[i]} = {a[i], W'(-$signed(a[i+1]))}; 2: {rot[i+1], rot[i]} = {W'(-$signed(a[i+1])), W'(-$signed(a[i]))}; 3: {rot[i+1], rot[i]} = {W'(-$signed(a[i])), a[i+1]}; endcase endfunction
 function automatic sv_t sub(input sv_t x); s_t m; m = x[0]; for (int i = 1; i < 4; i++) if ($signed(x[i]) > m) m = x[i]; for (int i = 0; i < 4; i++) sub[i] = $signed(x[i]) - m; endfunction endpackage
module o03 import at::*; (input clk, rst_n, input v_t q, k, v, input we, input [2:0] ts, output v_t o, output logic [3:0][7:0] pr, output logic [10:0] sum);
  v_t km [8], vm [8]; logic [2:0] wp; sv_t s, sd; v_t [3:0] vr, vq; logic [3:0][7:0] p;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp <= 0; else if (we) wp <= wp + 1; always_ff @(posedge clk) if (we) begin km[wp] <= rot(k, wp[1:0]); vm[wp] <= v; end
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin automatic logic [2:0] a = ts - 3'(i); s[i] <= dot(rot(q, ts[1:0]), we && a == wp ? rot(k, wp[1:0]) : km[a]); vr[i] <= we && a == wp ? v : vm[a]; end
  always_comb begin sd = sub(s); for (int i = 0; i < 4; i++) begin automatic logic [4:0] sh = 5'(-($signed(sd[i]) >>> 6)); p[i] = $signed(sd[i]) < -500 ? 8'd0 : 8'd255 >> sh; end end
  always_ff @(posedge clk) begin pr <= p; vq <= vr; sum <= 11'(p[0]) + p[1] + p[2] + p[3]; for (int h = 0; h < H; h++) begin automatic logic signed [19:0] t = 0; for (int i = 0; i < 4; i++) t += 20'($signed(vq[i][h]) * $signed({1'b0, pr[i]})); o[h] <= W'(t >>> 8); end end
endmodule

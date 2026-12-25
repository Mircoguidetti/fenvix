//C clk=2
module g_priv_501000016(input clk, input [3:0] a, input [1:0] b, output logic [7:0] y0, output logic [1:0] qo, output logic l);
  logic [7:0] v0; assign y0 = v0;
  logic [1:0] q; assign qo = q;
  function automatic logic fp(input p, x); logic u; if (p) u = x; return p ? u : ~x; endfunction
  function automatic logic fq(input [2:0] p); logic u; for (int i = 0; i < 3; i++) begin if (p[i]) begin u = p[(i+1)%3]; break; end end return |p ? u : 1'b0; endfunction
  task automatic tk(input p, x, output logic o); logic u; if (x) u = p; o = x & u; endtask
  always_comb tk((b[1] | a[3]), (a[2] & ~b[0]), v0[1]); assign v0[3] = (b[0] ^ a[1]);
  always_comb begin automatic logic [2:0] u1; if (fp(v0[1], b[0])) u1 = {(a[1] | v0[3]), (q[0] | v0[3]), (a[3] | a[3])}; {v0[6], v0[5], v0[2]} = fp(v0[1], b[0]) ? u1 : {(b[0] & ~v0[1]), (b[0] | a[3]), fp(a[1], v0[1])}; end
  always_comb begin : k2 logic [1:0] u2; case ({(a[3] ^ a[3]), fq({b[0], v0[2], v0[3]})}) 2'd0: u2 = {(a[3] & ~v0[6]), (a[3] | v0[5])}; 2'd1: u2[0] = fq({v0[5], v0[1], v0[3]}); default: ; endcase v0[4] = (a[3] ^ a[3]) ? v0[6] : u2[0]; v0[0] = (a[3] ^ a[3]) ? fq({v0[5], a[0], v0[3]}) : u2[0]; v0[7] = (a[3] ^ a[3]) ? (v0[5] & ~a[1]) : u2[0]; end
  always_ff @(posedge clk) begin q[0] <= (q[0] & ~b[0]); if (b[1]) q[1] <= (v0[6] ^ a[3]); end
  always_latch if (b[0]) l = fp(a[0], v0[0]);
endmodule

// DMA + descriptor, vector unit with lanes, LUT function (exp), rounding modes, ECC
package vec_pkg;
  localparam int LANES = 8;
  typedef enum logic [3:0] {V_ADD, V_SUB, V_MUL, V_MAC, V_MAX, V_MIN, V_RELU, V_EXP, V_SHR, V_CMPLT, V_SEL} vop_e;
  typedef struct packed { vop_e op; logic [2:0] vd, vs1, vs2; logic [LANES-1:0] mask; logic [3:0] imm; logic sat; } vinst_t;
  typedef logic signed [15:0] elem_t; typedef elem_t [LANES-1:0] vreg_t;
  function automatic logic [7:0][15:0] exp_lut(); for (int i = 0; i < 8; i++) exp_lut[i] = 16'(((1 << 12) + i * 443 + i * i * 23)); endfunction
  localparam logic [7:0][15:0] ELUT = exp_lut();
  function automatic elem_t clip(input logic signed [32:0] x, input logic sat); if (!sat) return x[15:0]; return x > 33'sd32767 ? 16'sh7fff : x < -33'sd32768 ? 16'sh8000 : x[15:0]; endfunction
  function automatic logic [7:0] ecc64(input logic [63:0] d); static logic [7:0][63:0] H = '{64'hff00000000ffff0f,64'h00ff00ffff0000f0,64'h0000ffff00ff00ff,64'hf0f0f0f0f0f0f0f0,64'hcccccccccccccccc,64'haaaaaaaaaaaaaaaa,64'h123456789abcdef1,64'hffffffff00000000}; foreach (H[i]) ecc64[i] = ^(d & H[i]); endfunction
endpackage
module lane import vec_pkg::*; (input logic clk, input logic en, input vinst_t i, input elem_t a, b, c, output elem_t y, output logic flag);
  logic signed [31:0] m; logic signed [32:0] r; logic f; assign m = a * b;
  always_comb begin r = 'x; f = 1'b0;
    case (i.op) inside
      V_ADD: r = a + b; V_SUB: r = a - b; V_MUL: r = (m + (32'sd1 <<< 14)) >>> 15; V_MAC: r = c + (m >>> i.imm);
      V_MAX, V_MIN: r = (a > b) ^ (i.op == V_MIN) ? a : b;
      V_RELU: r = a < 0 ? (a >>> i.imm) : a;
      V_EXP: begin automatic logic [15:0] e = ELUT[a[11:9]]; r = $signed({1'b0, e}) <<< a[14:12]; end
      V_SHR: r = i.imm[3] ? a >> b[3:0] : a >>> b[3:0];
      V_CMPLT: begin f = a < b; r = {33{f}}; end
      V_SEL: r = c[0] ? a : b;
    endcase end
  always_ff @(posedge clk) if (en) begin y <= clip(r, i.sat); flag <= f; end
endmodule
module e2 import vec_pkg::*; (input logic clk, rst_n, input logic iv, input vinst_t inst, input logic lv, input logic [2:0] la, input logic [LANES*16-1:0] ld, output vreg_t out, output logic [LANES-1:0] flags, output logic [1:0][7:0] ecc, output elem_t red);
  vreg_t vrf [8]; vreg_t a, b, c, y; vinst_t iq; logic vq; vreg_t aq, bq, cq; vinst_t i2; logic v2;
  assign a = v2 && i2.vd == inst.vs1 ? fwd(y, vrf[inst.vs1], i2.mask) : vrf[inst.vs1]; assign b = v2 && i2.vd == inst.vs2 ? fwd(y, vrf[inst.vs2], i2.mask) : vrf[inst.vs2]; assign c = vrf[inst.vd];
  function automatic vreg_t fwd(vreg_t n, o, logic [LANES-1:0] m); for (int l = 0; l < LANES; l++) fwd[l] = m[l] ? n[l] : o[l]; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {vq, v2} <= '0; else {v2, vq} <= {vq, iv};
  always_ff @(posedge clk) begin iq <= inst; i2 <= iq; if (iv) {aq, bq, cq} <= {a, b, c}; end
  lane l [LANES-1:0] (.clk, .en(vq), .i(iq), .a(aq), .b(bq), .c(cq), .y, .flag(flags));
  always_ff @(posedge clk) begin
    for (int k = 0; k < LANES; k++) if (v2 & i2.mask[k]) vrf[i2.vd][k] <= y[k];
    if (lv) vrf[la] <= ld;
  end
  assign out = y; assign ecc = {ecc64(y[7:4]), ecc64(y[3:0])};
  always_comb begin red = y[0]; for (int k = 1; k < LANES; k++) red = (y[k] > red) ? y[k] : red; end
endmodule

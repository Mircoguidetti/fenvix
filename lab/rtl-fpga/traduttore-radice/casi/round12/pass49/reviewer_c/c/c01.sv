//C c01 clk=2
// decoder + union + case inside + enum-indexed tables, scoreboard
package isa; 
  typedef enum logic [3:0] {U_ALU, U_MUL, U_LSU, U_VEC, U_BR} unit_e;
  typedef struct packed { logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op; } r_t;
  typedef struct packed { logic [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op; } i_t;
  typedef struct packed { logic [6:0] immh; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] imml; logic [6:0] op; } s_t;
  typedef union packed { logic [31:0] w; r_t r; i_t i; s_t s; } ins_t;
  typedef struct packed { unit_e u; logic [4:0] rd, a, b; logic wr, ub; logic signed [31:0] imm; logic ill; } uop_t;
  localparam int LAT [5] = '{1, 3, 2, 4, 1};
  localparam uop_t BAD = '{ill: 1'b1, u: U_ALU, default: '0};
endpackage
module c01 import isa::*; (input clk, rst_n, input ins_t [1:0] ins, input [1:0] iv, output uop_t [1:0] uo, output logic [1:0] uv, output logic [31:0] busy, output logic [2:0] n);
  function automatic uop_t dec(ins_t x);
    dec = '{rd: x.r.rd, a: x.r.rs1, b: x.r.rs2, u: U_ALU, default: '0};
    case (x.w) inside
      32'b???????_?????_?????_???_?????_0110011: begin dec.wr = 1; dec.ub = 1; dec.u = x.r.f7 == 7'd1 ? U_MUL : U_ALU; dec.ill = !(x.r.f7 == 0); end
      32'b???????_?????_?????_???_?????_0010011: begin dec.wr = 1; dec.imm = 32'(signed'(x.i.imm)); end
      32'b???????_?????_?????_0??_?????_0000011: begin dec.wr = 1; dec.u = U_LSU; dec.imm = {{20{x.i.imm[11]}}, x.i.imm}; end
      32'b???????_?????_?????_0??_?????_0100011: begin dec.ub = 1; dec.u = U_LSU; dec.imm = signed'({x.s.immh, x.s.imml}); end
      32'b???????_?????_?????_???_?????_1010111: begin dec.wr = |x.r.rd; dec.ub = 1; dec.u = U_VEC; end
      default: dec = BAD;
    endcase
  endfunction
  logic [4:0][2:0] sh [32]; uop_t [1:0] d; logic [1:0] go; logic [31:0] by;
  always_comb begin
    for (int i = 0; i < 2; i++) d[i] = dec(ins[i]);
    foreach (by[r]) by[r] = |sh[r];
    go[0] = iv[0] & ~by[d[0].a] & ~(d[0].ub & by[d[0].b]) & ~(d[0].wr & by[d[0].rd]);
    go[1] = go[0] & iv[1] & ~by[d[1].a] & ~(d[1].ub & by[d[1].b]) & ~(d[1].wr & by[d[1].rd]) & ~(d[0].wr & (d[0].rd == d[1].a | d[0].rd == d[1].rd | (d[1].ub & d[0].rd == d[1].b)));
  end
  assign busy = by; assign n = 3'($countones(go));
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin sh <= '{default: '0}; uv <= '0; uo <= '0; end
    else begin
      uv <= go; if (go != 0) uo <= d;
      foreach (sh[r]) for (int k = 0; k < 5; k++) sh[r][k] <= k < 4 ? sh[r][k+1] : '0;
      for (int i = 0; i < 2; i++) if (go[i] && d[i].wr && d[i].rd != 0) sh[d[i].rd][LAT[d[i].u] - 1] <= {1'b1, d[i].u[1:0]};
    end
endmodule

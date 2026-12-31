// tensor memory with 1RW macros, write data mask by lane, 2 pipeline stages, ECC with a generated H matrix, read modify write of partial words, `generate case` of the macro
module sram_1rw #(parameter int D = 256, W = 72) (input logic clk, ce, we, input logic [$clog2(D)-1:0] a, input logic [W-1:0] wd, output logic [W-1:0] rd);
  (* ram_style = "block" *) logic [W-1:0] mem [0:D-1]; always_ff @(posedge clk) if (ce) begin if (we) mem[a] <= wd; else rd <= mem[a]; end
endmodule
module c05 #(parameter int L = `ifdef SZ `SZ `else 2 `endif, D = 512) (input logic clk, rst_n, input logic v, we, input logic [$clog2(D)-1:0] a, input logic [L-1:0][63:0] wd, input logic [L-1:0][7:0] be, output logic rdy, output logic rv, output logic [L-1:0][63:0] rd, output logic [L-1:0] ce, ue);
  function automatic logic [7:0] col(input int i); int n; logic [7:0] c; n = 0; c = 0; for (int k = 1; k < 256; k++) if ($countones(8'(k)) == 3 || $countones(8'(k)) == 5) begin if (n == i) c = 8'(k); n++; end return c; endfunction
  typedef logic [63:0][7:0] hm_t; function automatic hm_t mk(); for (int i = 0; i < 64; i++) mk[i] = col(i); endfunction localparam hm_t H = mk();
  function automatic logic [7:0] chk(input logic [63:0] d); chk = 0; for (int i = 0; i < 64; i++) chk ^= H[i] & {8{d[i]}}; endfunction
  typedef enum logic [1:0] {IDLE, RMW_R, RMW_W} st_e; st_e st; logic [$clog2(D)-1:0] aq; logic [L-1:0][63:0] dq; logic [L-1:0][7:0] bq; logic full, rp; logic mce, mwe; logic [$clog2(D)-1:0] ma;
  logic [L-1:0][63:0] fx, mg; logic [L-1:0][71:0] mw, mr;
  assign full = &be, rdy = st == IDLE; assign mce = (st == IDLE && v) || st == RMW_W, mwe = st == RMW_W || (we && full), ma = st == RMW_W ? aq : a;
  for (genvar l = 0; l < L; l++) begin : g
    for (genvar h = 0; h < 2; h++) begin : hf
      logic [71:0] o; logic s; always_ff @(posedge clk) if (mce && !mwe) s <= ma[$clog2(D)-1];
      sram_1rw #(.D(D/2)) m (.clk, .ce(mce && ma[$clog2(D)-1] == h), .we(mwe), .a(ma[$clog2(D)-2:0]), .wd(mw[l]), .rd(o));
    end
    assign mr[l] = hf[0].s ? hf[1].o : hf[0].o;
    logic [7:0] sy; assign sy = mr[l][71:64] ^ chk(mr[l][63:0]);
    always_comb begin fx[l] = mr[l][63:0]; ce[l] = 0; for (int i = 0; i < 64; i++) if (sy == H[i]) begin fx[l][i] ^= 1; ce[l] = 1; end ue[l] = sy != 0 && !ce[l] && !$onehot(sy); for (int b = 0; b < 8; b++) mg[l][8*b +: 8] = bq[l][b] ? dq[l][8*b +: 8] : fx[l][8*b +: 8]; end
    assign mw[l] = st == RMW_W ? {chk(mg[l]), mg[l]} : {chk(wd[l]), wd[l]};
  end
  always_ff @(posedge clk) if (rdy && v) begin aq <= a; dq <= wd; bq <= be; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; rv <= 0; end else begin rv <= rdy && v && !we; case (st) IDLE: if (v && we && !full) st <= RMW_W; default: st <= IDLE; endcase end
  assign rd = fx;
endmodule

// 4-D stride address generator + descriptor table + AXI-like burst splitter (4KB boundary)
module dma #(parameter int unsigned AW = 40, LW = 16, ND = 4, NDESC = 8, parameter int unsigned BYTES = 64) (
  input logic clk, rst,
  input logic cfg_we, input logic [$clog2(NDESC)+$clog2(ND+1)-1:0] cfg_a, input logic [63:0] cfg_d,
  input logic go, input logic [$clog2(NDESC)-1:0] go_id, output logic busy, done,
  output logic ar_v, input logic ar_r, output logic [AW-1:0] ar_addr, output logic [7:0] ar_len, output logic [BYTES-1:0] first_strb);
  typedef struct packed { logic signed [31:0] stride; logic [LW-1:0] cnt; logic [15:0] rsvd; } dim_t;
  typedef struct packed { logic [63-AW:0] unused; logic [AW-1:0] base; } base_t;
  typedef struct { base_t b; dim_t dim [ND]; } desc_t;
  localparam OFF = $clog2(BYTES);
  dim_t dims [NDESC][ND]; base_t bases [NDESC];
  wire [$clog2(NDESC)-1:0] wi = cfg_a[$high(cfg_a) -: $clog2(NDESC)];
  wire [$clog2(ND+1)-1:0] wf = cfg_a[$clog2(ND+1)-1:0];
  always_ff @(posedge clk) if (cfg_we) begin if (wf == 0) bases[wi] <= base_t'(cfg_d); else if (wf <= ND) dims[wi][wf-1] <= cfg_d; end
  enum logic [1:0] {IDLE, LOAD, RUN, FLUSH} st;
  logic [LW-1:0] c [ND]; logic [AW-1:0] ptr [ND];
  logic [$clog2(NDESC)-1:0] id;
  logic [ND-1:0] last; logic [AW-1:0] nxt [ND];
  logic [LW-1:0] left; logic [AW-1:0] cur;
  always_comb foreach (last[i]) last[i] = c[i] + 1'b1 >= dims[id][i].cnt;
  always_comb for (int i = 0; i < ND; i++) nxt[i] = ptr[i] + AW'(signed'(dims[id][i].stride));
  wire [11-OFF:0] page = cur[11:OFF];
  wire [12-OFF:0] room = (1 << (12-OFF)) - page;
  wire [LW-1:0] blen = (left > room) ? room : left;
  assign ar_v = st == RUN && left != 0; assign ar_addr = {cur[AW-1:OFF], {OFF{1'b0}}}; assign ar_len = blen - 1;
  assign first_strb = {BYTES{1'b1}} << cur[OFF-1:0];
  assign busy = st != IDLE;
  always_ff @(posedge clk) begin
    done <= 1'b0;
    unique0 case (st)
      IDLE: if (go) begin id <= go_id; st <= LOAD; end
      LOAD: begin
        for (int i = 0; i < ND; i++) begin c[i] <= '0; ptr[i] <= bases[id].base; end
        cur <= bases[id].base; left <= dims[id][0].cnt; st <= RUN;
      end
      RUN: if (left == 0) begin
          automatic logic carry = 1'b1;
          for (int i = 1; i < ND; i++) if (carry) begin
            if (last[i]) c[i] <= '0;
            else begin
              c[i] <= c[i] + 1; carry = 1'b0;
              for (int j = 1; j <= i; j++) ptr[j] <= nxt[i];
              cur <= nxt[i];
            end
          end
          if (carry) st <= FLUSH; else left <= dims[id][0].cnt;
        end else if (ar_r) begin left <= left - blen; cur <= (cur & ~AW'(BYTES-1)) + (AW'(blen) << OFF); end
      FLUSH: begin done <= 1'b1; st <= IDLE; end
    endcase
    if (rst) begin st <= IDLE; done <= 0; left <= 0; end
  end
endmodule

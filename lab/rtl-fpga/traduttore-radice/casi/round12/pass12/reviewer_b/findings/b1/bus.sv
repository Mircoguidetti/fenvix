//T apb_top



interface apb_if #(AW=8,DW=32)(input logic pclk, presetn); logic [AW-1:0] paddr; logic psel, penable, pwrite; logic [DW-1:0] pwdata, prdata; logic [DW/8-1:0] pstrb; logic pready, pslverr;
  modport m(input prdata, pready, pslverr, pclk, presetn, output paddr, psel, penable, pwrite, pwdata, pstrb); modport s(import acc, output prdata, pready, pslverr, input pclk, presetn, paddr, psel, penable, pwrite, pwdata, pstrb);
  function automatic logic acc(); return psel & penable; endfunction
endinterface
module apb_m (apb_if.m b, input logic go, wr, input logic [7:0] a, input logic [31:0] d, input logic [3:0] be, output logic [31:0] q, output logic busy, err);
  typedef enum logic [1:0] {IDLE, SETUP, ACCESS} st_t; st_t st, nx;
  always_comb begin nx = st; unique case (st) IDLE: if (go) nx = SETUP; SETUP: nx = ACCESS; ACCESS: if (b.pready) nx = go ? SETUP : IDLE; default: nx = IDLE; endcase end
  always_ff @(posedge b.pclk or negedge b.presetn) if (!b.presetn) begin st <= IDLE; b.paddr <= 0; b.pwrite <= 0; b.pwdata <= 0; b.pstrb <= 0; q <= 0; err <= 0; end else begin st <= nx;
    if (nx == SETUP) begin b.paddr <= a; b.pwrite <= wr; b.pwdata <= d; b.pstrb <= wr ? be : '0; end
    if (st == ACCESS && b.pready) begin err <= b.pslverr; if (!b.pwrite) q <= b.prdata; end end
  assign b.psel = st != IDLE, b.penable = st == ACCESS, busy = st != IDLE;
endmodule
module apb_s (apb_if.s b, output logic [31:0] ctrl);
  logic [31:0] r [4]; logic [1:0] w; logic hit;
  assign hit = b.paddr[7:4] == 4'h1; assign b.pready = w == 2'd2; assign b.pslverr = b.pready & ~hit;
  always_comb begin b.prdata = 'x; if (hit) b.prdata = r[b.paddr[3:2]]; else b.prdata = 32'hdead_beef; end
  always_ff @(posedge b.pclk, negedge b.presetn) if (~b.presetn) begin w <= 0; r <= '{default:0}; end else begin
    if (b.acc() && !b.pready) w <= w + 1; else w <= 0;
    if (b.acc() && b.pready && b.pwrite && hit) foreach (b.pstrb[i]) if (b.pstrb[i]) r[b.paddr[3:2]][i*8 +: 8] <= b.pwdata[i*8 +: 8]; end
  assign ctrl = r[0];
endmodule
module apb_top (input logic clk, rst_n, go, wr, input logic [7:0] a, input logic [31:0] d, input logic [3:0] be, output logic [31:0] q, ctrl, output logic busy, err);
  apb_if #(.AW(8)) bus (.pclk(clk), .presetn(rst_n)); apb_m m (.b(bus), .*); apb_s s (.b(bus.s), .ctrl);
endmodule
module regs_be #(parameter N=8, W=32)(input clk, rst, input we, input [2:0] wa, ra, input [W/8-1:0] be, input [W-1:0] wd, output reg [W-1:0] rd, output [N*W-1:0] all_, input [N-1:0] hw_set);
  reg [W-1:0] f [0:N-1]; genvar g, b;
  generate for (g=0; g<N; g=g+1) begin : R
    for (b=0;b<W/8;b=b+1) begin : B
      always @(posedge clk) if (rst) f[g][b*8+:8] <= g*16+b; else if (we && wa==g && be[b]) f[g][b*8+:8] <= (g==7) ? f[g][b*8+:8] & ~wd[b*8+:8] : wd[b*8+:8]; else if (g==7 && b==0) f[g][7:0] <= f[g][7:0] | hw_set;
    end assign all_[g*W+:W] = f[g]; end endgenerate
  always @(posedge clk) rd <= f[ra];
endmodule
module wb2 (input clk_i, rst_i, input [1:0] cyc, stb, we, input [1:0][15:0] adr, dat, output logic [1:0] ack, output logic [15:0] sdat, sadr, output logic scyc, swe, input sack, input [15:0] rdat, output logic [15:0] qdat);
  logic own, lock;
  always_ff @(posedge clk_i) if (rst_i) begin own <= 0; lock <= 0; end else if (!lock) begin if (cyc[own]) lock <= 1; else if (cyc[~own]) begin own <= ~own; lock <= 1; end end else if (!cyc[own]) begin lock <= 0; own <= ~own; end
  always_comb begin {scyc, swe, sadr, sdat} = '0; ack = '0; if (lock) begin scyc = cyc[own] & stb[own]; swe = we[own]; sadr = adr[own]; sdat = dat[own]; ack[own] = sack; end end
  always_ff @(posedge clk_i) if (sack & ~swe) qdat <= rdat;
endmodule
module axil (input logic aclk, aresetn, input logic awv, output logic awr, input logic [5:0] awa, input logic wv, output logic wr, input logic [31:0] wd, input logic [3:0] ws, output logic bv, input logic br, output logic [1:0] bresp, input logic arv, output logic arr, input logic [5:0] ara, output logic rv, input logic rr, output logic [31:0] rd, output logic [1:0] rresp);
  logic [31:0] mem [0:9]; logic awen; logic [5:0] aw; integer k;
  always_ff @(posedge aclk) if (!aresetn) begin awr <= 0; wr <= 0; bv <= 0; awen <= 1; bresp <= 0; end else begin
    if (~awr && awv && wv && awen) begin awr <= 1; awen <= 0; aw <= awa; end else begin if (br && bv) awen <= 1; awr <= 0; end
    wr <= ~wr && wv && awv && awen;
    if (awr && awv && ~bv && wr && wv) begin bv <= 1; bresp <= aw[5:2] < 10 ? 2'b00 : 2'b10; end else if (br && bv) bv <= 0; end
  always_ff @(posedge aclk) if (!aresetn) for (k=0;k<10;k=k+1) mem[k] <= 0; else if (awr & awv & wr & wv) case (aw[5:2]) 0,1,2,3,4,5,6,7,8,9: for (k=0;k<4;k=k+1) if (ws[k]) mem[aw[5:2]][k*8+:8] <= wd[k*8+:8]; default: ; endcase
  always_ff @(posedge aclk) if (!aresetn) begin arr <= 0; rv <= 0; rresp <= 0; rd <= 0; end else begin arr <= ~arr & arv; if (arr & arv & ~rv) begin rv <= 1; rd <= ara[5:2] < 10 ? mem[ara[5:2]] : 32'h0; end else if (rv & rr) rv <= 0; end
endmodule

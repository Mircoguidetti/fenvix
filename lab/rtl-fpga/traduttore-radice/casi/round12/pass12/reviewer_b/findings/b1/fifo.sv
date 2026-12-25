//T fifo_top
//T afifo
//T skid
//T fwft
//T fifo_struct
package p; typedef struct packed { logic [3:0] id; logic last; logic [15:0] data; logic [1:0] strb; } beat_t;
  function automatic logic [15:0] mask(input logic [15:0] d, input logic [1:0] s); for (int i=0;i<2;i++) mask[8*i+:8] = s[i] ? d[8*i+:8] : 8'h0; endfunction
endpackage
module fifo #(parameter W=8, D=6, localparam A=$clog2(D)) (input logic clk, rst_n, push, pop, input logic [W-1:0] din, output logic [W-1:0] dout, output logic full, empty, output logic [A:0] cnt);
  logic [W-1:0] mem [D]; logic [A-1:0] wp, rp;
  assign full = cnt == D; assign empty = cnt == 0;
  wire do_push = push & ~full, do_pop = pop & ~empty;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; cnt <= '0; end else begin
    if (do_push) wp <= wp == A'(D-1) ? '0 : wp + 1'b1;
    if (do_pop) rp <= rp == A'(D-1) ? '0 : rp + 1'b1;
    unique case ({do_push, do_pop}) 2'b10: cnt <= cnt + 1; 2'b01: cnt <= cnt - 1; default: ; endcase
  end
  always_ff @(posedge clk) if (do_push) mem[wp] <= din;
  assign dout = mem[rp];
endmodule
module fifo_top (input logic clk, rst_n, input logic [1:0] push, pop, input logic [11:0] d, output logic [11:0] q0, q1, output logic [3:0] f, output logic [6:0] c);
  logic [2:0] c0; logic [3:0] c1;
  fifo #(12,3) a(.clk, .rst_n, .push(push[0]), .pop(pop[0]), .din(d), .dout(q0), .full(f[0]), .empty(f[1]), .cnt(c0));
  fifo #(.W(12)) b(.clk, .rst_n, .push(push[1]), .pop(pop[1]), .din(q0), .dout(q1), .full(f[2]), .empty(f[3]), .cnt(c1));
  assign c = {c1,c0};
endmodule
module afifo #(parameter W=9,A=3)(input logic wclk, wrst_n, rclk, rrst_n, wen, ren, input logic [W-1:0] wd, output logic [W-1:0] rd, output logic wfull, rempty);
  logic [W-1:0] mem[1<<A]; logic [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2, wbn, wgn, rbn, rgn;
  assign wbn = wb + (A+1)'(wen & ~wfull), wgn = (wbn>>1)^wbn, rbn = rb + (A+1)'(ren & ~rempty), rgn = (rbn>>1)^rbn;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb,wg,wq2,wq1} <= '0; else begin {wb,wg} <= {wbn,wgn}; {wq2,wq1} <= {wq1,rg}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) {rb,rg,rq2,rq1} <= '0; else begin {rb,rg} <= {rbn,rgn}; {rq2,rq1} <= {rq1,wg}; end
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) wfull <= 0; else wfull <= wgn == {~wq2[A:A-1], wq2[A-2:0]};
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) rempty <= 1; else rempty <= rgn == rq2;
  always @(posedge wclk) if (wen && !wfull) mem[wb[A-1:0]] <= wd;
  assign rd = mem[rb[A-1:0]];
endmodule
module skid import p::*; (input logic clk, rst, input logic s_v, output logic s_r, input beat_t s_b, output logic m_v, input logic m_r, output beat_t m_b);
  beat_t hold; logic hv;
  assign s_r = ~hv;
  always_ff @(posedge clk) begin
    if (rst) begin m_v <= 0; hv <= 0; end
    else begin
      if (s_v && s_r && m_v && !m_r) begin hv <= 1; hold <= s_b; end
      else if (m_r) hv <= 0;
      if (!m_v || m_r) begin m_v <= s_v || hv; m_b <= hv ? hold : s_b; m_b.data <= mask(hv ? hold.data : s_b.data, hv ? hold.strb : s_b.strb); end
    end
  end
endmodule
module fwft (input logic clk, srst, input logic wr, input logic [31:0] di, input logic rd, output logic [31:0] do_, output logic v, output logic [4:0] lvl);
  reg [31:0] ram [0:15]; reg [3:0] w, r; reg [31:0] q; reg qv;
  wire e = lvl == 0; wire fetch = !e && (!qv || rd);
  always @(posedge clk) begin
    if (wr && lvl < 16) begin ram[w] <= di; w <= w + 1; end
    if (fetch) begin q <= ram[r]; r <= r + 1; qv <= 1; end else if (rd) qv <= 0;
    lvl <= lvl + (wr && lvl < 16) - fetch;
    if (srst) begin w <= 0; r <= 0; qv <= 0; lvl <= 0; end
  end
  assign do_ = q; assign v = qv;
endmodule
module fifo_struct import p::*; (input logic clk, rst_n, input beat_t i, input logic en, input logic [1:0] sel, output beat_t o, output logic [22:0] flat);
  beat_t [3:0] sr;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sr <= '{default: '{id: 4'h5, last: 1'b1, default: '0}}; else if (en) begin sr <= {sr[2:0], i}; sr[2].data[15:8] <= sr[1].data[7:0] ^ {6'b0, sr[3].strb}; end
  assign o = sr[sel]; assign flat = {sr[sel ^ 2'd1].id, sr[0].data[sel*4+:4], 13'(sr[3] >> sel), 2'(sr[1].strb + sel)};
endmodule

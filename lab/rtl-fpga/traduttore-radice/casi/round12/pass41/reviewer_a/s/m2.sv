interface mem_if #(parameter AW = 4, DW = 16); logic req, we, gnt, rvalid; logic [AW-1:0] addr; logic [DW/8-1:0] be; logic [DW-1:0] wdata, rdata;
  modport m(output req, we, addr, be, wdata, input gnt, rvalid, rdata, import idle); modport s(input req, we, addr, be, wdata, output gnt, rvalid, rdata);
  function automatic logic idle(); return !req || gnt; endfunction endinterface
module sub_bank #(parameter AW = 3, DW = 16, bit REG = 0)(input logic clk, rst_n, mem_if.s p);
  logic [DW-1:0] m [2**AW]; logic [DW-1:0] rd; logic v;
  always_ff @(posedge clk) if (p.req) begin if (p.we) foreach (p.be[i]) if (p.be[i]) m[p.addr[AW-1:0]][8*i +: 8] <= p.wdata[8*i +: 8]; rd <= m[p.addr[AW-1:0]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= 0; else v <= p.req & ~p.we;
  if (REG) begin : r logic [DW-1:0] rr; logic vv; always_ff @(posedge clk) begin rr <= rd; vv <= v; end assign p.rdata = rr; assign p.rvalid = vv; end else begin : n assign p.rdata = rd; assign p.rvalid = v; end
  assign p.gnt = 1'b1;
endmodule
module m2 #(parameter N = 6)(input logic clk, rst, input logic [N-1:0] vi, input logic [N-1:0][9:0] di, output logic [N-1:0] vo, output logic [N-1:0][9:0] dout, output logic [3:0] occ);  // ring
  typedef struct packed {logic v; logic [2:0] dst; logic [6:0] p;} flit; flit [N-1:0] r; flit nx [N];
  always_comb begin occ = 0; for (int i = 0; i < N; i++) begin automatic int p = i == 0 ? N - 1 : i - 1; nx[i] = r[p]; vo[i] = r[p].v && r[p].dst == i; dout[i] = vo[i] ? {r[p].dst, r[p].p} : '0; if (vo[i]) nx[i].v = 1'b0; if (!nx[i].v && vi[i]) nx[i] = '{v: 1'b1, dst: di[i][9:7], p: di[i][6:0]}; occ += r[i].v; end end
  always_ff @(posedge clk) if (rst) r <= '0; else for (int i = 0; i < N; i++) r[i] <= nx[i];
endmodule

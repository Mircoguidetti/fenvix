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
module m1(input logic clk, rst_n, input logic [1:0] rq, we, input logic [1:0][3:0] ad, input logic [1:0][1:0] be, input logic [1:0][15:0] wd, output logic [1:0] gn, rv, output logic [1:0][15:0] rd);
  mem_if #(4, 16) h [2](); mem_if #(3, 16) b [2](); logic [1:0][1:0] sel; logic pr; logic [1:0][1:0] dl;
  for (genvar i = 0; i < 2; i++) begin : g
    assign h[i].req = rq[i]; assign h[i].we = we[i]; assign h[i].addr = ad[i]; assign h[i].be = be[i]; assign h[i].wdata = wd[i]; assign gn[i] = h[i].gnt; assign rv[i] = h[i].rvalid; assign rd[i] = h[i].rdata;
    assign sel[i] = {h[1].req & h[1].addr[0] == i, h[0].req & h[0].addr[0] == i};
    always_comb begin b[i].req = |sel[i]; if (sel[i][0] && !(sel[i][1] && pr)) begin b[i].we = h[0].we; b[i].addr = h[0].addr[3:1]; b[i].be = h[0].be; b[i].wdata = h[0].wdata; end else begin b[i].we = h[1].we; b[i].addr = h[1].addr[3:1]; b[i].be = h[1].be; b[i].wdata = h[1].wdata; end end
    sub_bank #(.REG(i == 1)) k(clk, rst_n, b[i]);
  end
  assign h[0].gnt = h[0].req & ~(sel[h[0].addr[0]][1] & pr); assign h[1].gnt = h[1].req & ~(sel[h[1].addr[0]][0] & ~pr);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pr <= 0; dl <= '0; end else begin pr <= ~pr; dl <= {dl[0], ad[1][0], ad[0][0]}; end
  assign h[0].rdata = dl[0][0] ? b[1].rdata : b[0].rdata; assign h[1].rdata = dl[0][1] ? b[1].rdata : b[0].rdata; assign h[0].rvalid = b[0].rvalid | b[1].rvalid; assign h[1].rvalid = b[0].rvalid & ~h[1].idle();
endmodule

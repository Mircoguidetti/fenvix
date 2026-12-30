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
module m3(input logic clk, rst_n, input logic [15:0] a, b, input logic [2:0] f, output logic [15:0] y, output logic [3:0] fl);  // simd alu with a packed union
  typedef union packed { logic [15:0] w; logic [1:0][7:0] b; logic [3:0][3:0] n; } u; u ua, ub, uy; assign ua = a; assign ub = b;
  logic [4:0] c4 [4]; always_comb begin uy = '0; fl = '0; foreach (c4[i]) c4[i] = ua.n[i] + ub.n[i];
    priority casez ({f, a[15]}) 4'b000?: uy.w = ua.w + ub.w; 4'b001?: for (int i = 0; i < 2; i++) {fl[i], uy.b[i]} = ua.b[i] - ub.b[i]; 4'b010?: foreach (c4[i]) begin uy.n[i] = c4[i][4] ? 4'hf : c4[i][3:0]; fl[i] = c4[i][4]; end
      4'b0110: uy.w = $signed(ua.w) >>> ub.n[0]; 4'b0111: uy.w = 16'($signed(ua.b[1]) * $signed(ub.b[0])); 4'b1000, 4'b1010: uy = u'({<<4{ua}}); 4'b11??: uy.w = {16{$countones(ua.w) > $countones(ub.w)}} ^ (ua.w & -ua.w); default: uy.w = ua.w / (ub.w | 16'd1); endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= '0; else y <= uy;
endmodule

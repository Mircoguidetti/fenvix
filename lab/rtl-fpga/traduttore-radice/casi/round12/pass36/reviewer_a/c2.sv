interface axis_if #(parameter int W=32); logic tv, tr, tl; logic [W-1:0] td; logic [W/8-1:0] tk; modport src(output tv,tl,td,tk,input tr, import fire); modport dst(input tv,tl,td,tk,output tr, import fire); function automatic logic fire(); return tv & tr; endfunction endinterface
module skid #(parameter W=32)(input logic clk, rst_n, axis_if.dst i, axis_if.src o); logic [W-1:0] bd; logic [W/8-1:0] bk; logic bl, bv; assign i.tr = !bv; 
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bv <= 0; o.tv <= 0; o.td <= '0; o.tk <= '0; o.tl <= 0; bd<='0; bk<='0; bl<=0; end else begin
  if (o.tr || !o.tv) begin if (bv) begin {o.td,o.tk,o.tl} <= {bd,bk,bl}; o.tv <= 1; bv <= 0; end else begin o.td <= i.td; o.tk<=i.tk; o.tl<=i.tl; o.tv <= i.tv; end end
  else if (i.fire()) begin bd <= i.td; bk<=i.tk; bl<=i.tl; bv <= 1; end end endmodule
module c2 #(parameter N=2)(input logic clk, rst_n, input logic [N-1:0] v, l, input logic [N-1:0][31:0] d, input logic [N-1:0][3:0] k, output logic [N-1:0] r, input logic orr, output logic [31:0] od, output logic [3:0] ok, output logic ov, ol, output logic [15:0] cs);
 axis_if #(32) a[N](); axis_if #(32) b[N](); axis_if #(32) z(); logic sel, lock;
 logic [N-1:0] bv, bl; logic [N-1:0][31:0] bd; logic [N-1:0][3:0] bk;
 for (genvar g=0; g<N; g++) begin : s assign a[g].tv=v[g], a[g].tl=l[g], a[g].td=d[g], a[g].tk=k[g], r[g]=a[g].tr; skid #(32) u(.clk,.rst_n,.i(a[g]),.o(b[g])); assign bv[g]=b[g].tv, bl[g]=b[g].tl, bd[g]=b[g].td, bk[g]=b[g].tk; assign b[g].tr = sel==g && z.tr; end
 assign z.tv=bv[sel], z.tl=bl[sel], z.td=bd[sel], z.tk=bk[sel], z.tr=orr; assign ov=z.tv, ol=z.tl, od=z.td, ok=z.tk;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sel<=0; lock<=0; cs<=0; end else begin if (z.fire()) begin lock <= !z.tl; for (int i=0;i<4;i++) if (z.tk[i]) cs <= cs ^ {z.td[i*8+:8], cs[15:8]}; if (z.tl) begin sel <= ~sel; cs<='1; end end else if (!lock && !bv[sel]) sel <= ~sel; end
endmodule

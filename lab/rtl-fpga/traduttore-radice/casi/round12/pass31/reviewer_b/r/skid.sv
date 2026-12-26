interface st_if #(parameter type T=logic [7:0]); T d; logic v, r; logic l; modport src(output d,v,l, input r); modport dst(input d,v,l, output r); function automatic logic fire(); return v & r; endfunction endinterface
module skidb #(parameter type T=logic[7:0])(input clk, input rst_n, st_if.dst i, st_if.src o); T h; logic hv, hl;
 assign i.r = !hv; assign o.v = hv | i.v; assign o.d = hv ? h : i.d; assign o.l = hv ? hl : i.l;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) hv<=0; else if(o.v & ~o.r) hv<=1; else hv<=0;
 always_ff @(posedge clk) if(i.v & i.r) begin h<=i.d; hl<=i.l; end endmodule
module skid(input clk, input rst_n, input [20:0] d, input v, l, output r, output [20:0] q, output qv, ql, input qr, output logic [7:0] n);
 typedef struct packed { logic [12:0] a; logic signed [7:0] b; } p_t; st_if #(p_t) c[4](); assign c[0].d=d; assign c[0].v=v; assign c[0].l=l; assign r=c[0].r;
 generate for(genvar k=0;k<3;k++) begin:g skidb #(p_t) s(.clk,.rst_n,.i(c[k]),.o(c[k+1])); end endgenerate
 assign q={c[3].d.a, 8'(-c[3].d.b)}; assign qv=c[3].v; assign ql=c[3].l; assign c[3].r=qr; always_ff @(posedge clk or negedge rst_n) if(!rst_n) n<=0; else if(c[3].fire()) n<=c[3].l?0:n+1;
endmodule

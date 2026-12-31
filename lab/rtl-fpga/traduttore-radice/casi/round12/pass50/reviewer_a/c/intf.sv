interface axis #(parameter W=8)(input clk); logic v, r, last; logic [W-1:0] d; modport m(output v, d, last, input r); modport s(input v, d, last, output r); wire fire = v & r; endinterface
module skid #(parameter W=8)(input clk, rst, axis.s i, axis.m o); logic [W:0] b; logic f;
 assign i.r = ~f; assign o.v = i.v | f; assign {o.last,o.d} = f ? b : {i.last,i.d};
 always_ff @(posedge clk) if (rst) f<=0; else if (i.fire & ~o.r) begin f<=1; b<={i.last,i.d}; end else if (o.r) f<=0; endmodule
module t #(parameter N=3)(input clk, rst, input v, l, input [7:0] d, input r, output logic vo, lo, ro, output logic [7:0] q, output logic [3:0] cnt);
 axis #(8) c[N+1](clk); assign c[0].v = v, c[0].d = d, c[0].last = l, ro = c[0].r, vo=c[N].v, q=c[N].d, lo=c[N].last, c[N].r=r;
 for (genvar i=0;i<N;i++) begin : g skid #(.W(8)) u(.clk, .rst, .i(c[i]), .o(c[i+1])); end
 always_ff @(posedge clk) if (rst) cnt<='0; else cnt <= cnt + c[0].fire - c[N].fire;
endmodule

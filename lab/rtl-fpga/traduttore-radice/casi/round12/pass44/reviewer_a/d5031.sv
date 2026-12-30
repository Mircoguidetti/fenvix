module t(input clk, rst, en, input [1:0] b, input [2:0] c, input [7:0] d, input logic [7:0] d0, d1, output logic [47:0] o0,o1,o2,o3, output logic [7:0] o4,o5);
logic [45:-2] m;
logic [45:-2] n;
logic [45:-2] q;
logic [45:-2] l;
wire [23:0] w = 24'({d,d1,d0,d});
function automatic logic [7:0] f(input logic [7:0] x, y); f=x; for (int k=0;k<8;k++) if (y[k]) begin f[k]=!f[k]; break; end endfunction
task automatic t(input logic bk, input logic [7:0] v, inout logic [45:-2] z); z[((bk)*3+(0))*8-2 +: 8] = v; if (v[0]) z[((!bk)*3+(2))*8-2 +: 8] = v ^ z[((bk)*3+(0))*8-2 +: 8]; endtask
always_comb begin n = '0;
   for (int unsigned i0=0; i0<3; i0=(i0+1)) begin t(b[0], '0, n); n[(((b[0]^c[1]))*3+((b[0]?2:0)))*8-2 +: 8] = 8'(8'(8'(d>>1) - 8'(d>>i0)) ^ 8'(8'(d>>2) | 8'(d>>i0))); end
   n[(((b[0]^c[1]))*3+((c%3)))*8-2 +: 8] = 8'(d>>c[1:0]); end
always_ff @(posedge clk) m <= n;
always_ff @(posedge clk) begin q = m;
   q[((1'(b))*3+((b[1]?2:0)))*8-2 +: 8] = (b!=0 ? 8'(q[((b[0])*3+(2))*8-2 +: 8] ^ q[((1)*3+(2))*8-2 +: 8]) : 8'('0 & q[(((1-b[0]))*3+(2))*8-2 +: 8]));
   if (^d) begin q[(((b[0]^c[1]))*3+((b[0]?2:0)))*8-2 +: 8] = q[(((b==2))*3+(2))*8-2 +: 8];  end else begin q[(((b==2))*3+((b[0]?2:0)))*8-2 +: 8] = f(q[(((b==2))*3+((b[1]?2:2)))*8-2 +: 8], 8'(m[(((b==2))*3+((b[0]?2:0)))*8-2 +: 8] + 8'(d>>c[1:0]))); end
   q[((0)*3+(2))*8-2 +: 8] = q[((1)*3+(2))*8-2 +: 8]; end
always_latch if (clk) begin  for (int bb=0; bb<2; bb++) for (int i0=0; i0<3; i0++) begin l[((b[0])*3+(((i0+2)%3)))*8-2 +: 8] = (n[((bb)*3+((2-i0)))*8-2 +: 8] < '1 ? q[((1'(b))*3+((b[0]?2:0)))*8-2 +: 8] : 8'(q[((!b[0])*3+(i0))*8-2 +: 8] - q[((bb)*3+(1))*8-2 +: 8])); if (b!=0) begin if (b!=0) begin l[(((b[0]^c[1]))*3+((c%3)))*8-2 +: 8] = '1; l[(((c[0]?1:0))*3+((i0==0?2:i0-1)))*8-2 +: 8] = f(8'(8'(d>>c[1:0]) & n[((bb)*3+(2))*8-2 +: 8]), '0); end  end l[((bb)*3+(i0))*8-2 +: 8] = f(d0, 8'(8'(d>>c[1:0]) ^ 8'(d>>i0))); end
   for (int i1=0; i1<3; i1++) begin t(c[0], 8'(n[(((c[0]?1:0))*3+(2))*8-2 +: 8] + '0), l); l[(((1-b[0]))*3+(0))*8-2 +: 8] = 8'(f(n[((1)*3+(((i1+b[0])%3)))*8-2 +: 8], 8'(d>>c[1:0])) ^ '1); end
   for (int bb=0; bb<2; bb++) for (int i2=0; i2<3; i2++) begin l[((bb)*3+((i2==0?2:i2-1)))*8-2 +: 8] = f('0, f(q[((bb)*3+(2))*8-2 +: 8], n[((bb)*3+(2))*8-2 +: 8])); end end
assign o0=m; assign o1=n; assign o2=q; assign o3=l;
assign o4 = m[((!b[0])*3+(2))*8-2 +: 8] ^ n[(((b[0]^c[1]))*3+((c%3)))*8-2 +: 8]; assign o5 = q[(((1-b[0]))*3+((b[1]?0:0)))*8-2 +: 8] + l[((b[0])*3+((b[0]?2:0)))*8-2 +: 8];
endmodule


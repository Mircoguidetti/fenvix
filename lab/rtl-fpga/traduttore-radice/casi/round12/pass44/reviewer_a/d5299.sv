module t(input clk, rst, en, input [1:0] b, input [2:0] c, input [7:0] d, input logic [3:0] d0, d1, output logic [59:0] o0,o1,o2,o3, output logic [3:0] o4,o5);
logic [59:0] m;
logic [59:0] n;
logic [59:0] q;
logic [59:0] l;
wire [19:0] w = 20'({d,d1,d0,d});
function automatic logic [3:0] f(input logic [3:0] x, y); f = x ^ 4'(y>>1); endfunction
task automatic t(input logic bk, input logic [3:0] v, inout logic [59:0] z); z[((bk)*5+(0))*4 +: 4] = v; if (v[0]) z[((!bk)*5+(4))*4 +: 4] = v ^ z[((bk)*5+(0))*4 +: 4]; endtask
always_comb begin n = '0;
   for (int i0=4; i0>=0; i0--) begin t(b[0], 4'(4'(d>>c[1:0]) + '0), n); n[((0)*5+(i0))*4 +: 4] = 4'(4'(n[(((b[0]?2:c[0]))*5+(0))*4 +: 4] + n[(((b==2))*5+((b[0]?4:0)))*4 +: 4]) | n[((~b[0])*5+(i0))*4 +: 4]); end
   for (int i1=0; i1<5; i1++) begin if (b!=0) begin if (c[0]) begin n[((1)*5+(((i1+4)%5)))*4 +: 4] = 4'(d>>1);  end  end else begin n[((~b[0])*5+(0))*4 +: 4] = 4'(n[(((1-b[0]))*5+((b[0]?4:0)))*4 +: 4] - 4'(d>>2)); end if (i1 == b) begin if (|d0) begin n[(((b[0]?2:c[0]))*5+(i1))*4 +: 4] = 4'(4'(d>>2) - 4'('0 & m[(((b%3))*5+(((i1+1)%5)))*4 +: 4])); n[((0)*5+(((i1+1)%5)))*4 +: 4] = '0; end n[(((b[0]^c[1]))*5+(4))*4 +: 4] = '1; end else begin n[(((1-b[0]))*5+(4))*4 +: 4] = 4'(m[(((c[0]?1:0))*5+((b[1]?3:4)))*4 +: 4] & 4'(4'(d>>i1) + n[((!b[0])*5+(((i1+4)%5)))*4 +: 4])); end if (en) begin if (en) begin n[((!b[0])*5+((4-i1)))*4 +: 4] = n[(((b[0]?2:c[0]))*5+(((i1+b[0])%5)))*4 +: 4];  end n[(((b[0]^c[1]))*5+(((i1+4)%5)))*4 +: 4] = q[((!b[0])*5+((c%5)))*4 +: 4]; end end
   n[((1)*5+(2))*4 +: 4] = 4'(d>>2); end
always_ff @(posedge clk) if (rst) m <= '0; else begin 
   for (int i0=0; i0<5; i0++) begin m[(((b==3?0:b))*5+(((i0+1)%5)))*4 +: 4] <= f(4'(n[((1)*5+((c%5)))*4 +: 4] ^ '0), (b!=0 ? m[((2)*5+((4-i0)))*4 +: 4] : n[(((b==3?0:b))*5+((c%5)))*4 +: 4])); end
   m[(((1-b[0]))*5+(4))*4 +: 4] <= 4'(4'(d>>1) & m[(((b==3?0:b))*5+(4))*4 +: 4]); end
always_ff @(posedge clk) begin q = n;
   for (int i0=4; i0>=0; i0--) begin if (b!=0) begin q[((1)*5+(((i0+1)%5)))*4 +: 4] = f(m[((~b[0])*5+((b[1]?3:0)))*4 +: 4], 4'(d>>2));  end else begin if (!en) continue; end t(c[0], (en ? '1 : m[(((b%3))*5+(i0))*4 +: 4]), q); end end
always_latch if (!clk) begin  for (int i0=4; i0>=0; i0--) begin l[((1)*5+((4-i0)))*4 +: 4] = q[(((b==2))*5+((b[0]?4:0)))*4 +: 4]; if (b!=0) begin l[((0)*5+((c%5)))*4 +: 4] = (^d ? 4'(m[(((b[0]?2:c[0]))*5+(i0))*4 +: 4] + m[((0)*5+(i0))*4 +: 4]) : q[(((b%3))*5+((i0==0?4:i0-1)))*4 +: 4]); l[((b[0])*5+(((i0+4)%5)))*4 +: 4] = 4'(d>>i0); end if ('1 > d1) begin if (|d0) continue; if (c==1) continue; end else begin l[(((b==3?0:b))*5+((i0==0?4:i0-1)))*4 +: 4] = d1; end end
   l[((1)*5+((c%5)))*4 +: 4] = 4'(q[(((b[0]^c[1]))*5+((b[0]?4:0)))*4 +: 4] & q[((2)*5+(4))*4 +: 4]);
   for (int i2=0; i2<5; i2++) begin l[((2)*5+((b[0]?4:0)))*4 +: 4] = q[(((b[0]?2:c[0]))*5+((b[1]?4:0)))*4 +: 4]; t(b[0], n[(((b%3))*5+((b[1]?4:1)))*4 +: 4], l); end end
assign o0=m; assign o1=n; assign o2=q; assign o3=l;
assign o4 = m[(((b[0]?2:c[0]))*5+((c%5)))*4 +: 4] ^ n[(((b%3))*5+((b[1]?4:1)))*4 +: 4]; assign o5 = q[(((b[0]^c[1]))*5+((c%5)))*4 +: 4] + l[((!b[0])*5+((b[0]?4:0)))*4 +: 4];
endmodule


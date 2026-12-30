module t(input clk, rst, en, input [1:0] b, input [2:0] c, input [7:0] d, input logic [2:0] d0, d1, output logic [29:0] o0,o1,o2,o3, output logic [2:0] o4,o5);
logic [1:0][4:0][2:0] m;
logic [1:0][4:0][2:0] n;
logic [1:0][4:0][2:0] q;
logic [1:0][4:0][2:0] l;
wire [14:0] w = 15'({d,d1,d0,d});
function automatic logic [2:0] f(input logic [2:0] x, y); if (x<y) return y; f = x+1; endfunction
task automatic t(input logic bk, input logic [2:0] v, inout logic [1:0][4:0][2:0] z); z[bk][0] = v; if (v[0]) z[!bk][4] = v ^ z[bk][0]; endtask
always_comb begin n = q;
   if (b!=0) begin n[!b[0]][4] = n[(1-b[0])][1];  end
   n[!b[0]][(b[0]?4:0)] = 3'((|d0 ? d0 : 3'(d>>1)) - 3'(n[b[0]][(b[0]?4:0)] ^ m[0][(b[0]?4:0)]));
   for (int unsigned i2=0; i2<5; i2=(i2+1)) begin t(c[0], 3'(d>>2), n); if (n[(b[0]^c[1])][(4-i2)] < m[1'(b)][i2]) begin n[b[0]] = w; n[0][4] = 3'('1 - 3'(3'(d>>c[1:0]) - m[(1-b[0])][(b[1]?2:4)])); end else begin n[1][(b[0]?4:0)] = f(3'(3'(d>>1) | 3'(d>>i2)), 3'(n[1][((i2+b[0])%5)] - '0)); end end end
always_ff @(posedge clk) if (rst) m <= '0; else begin 
   m[1'(b)][3] <= m[!b[0]][(b[1]?0:0)];
   for (int bb=0; bb<2; bb++) for (int i1=0; i1<5; i1++) begin if (en) break; end end
always_ff @(posedge clk) begin for (int unsigned i0=0; i0<5; i0=(i0+1)) begin q[0][1] <= q[b[0]][(i0==0?4:i0-1)]; case (c[1:0]) 0: begin if (c[1]&&en) begin q[(b[0]^c[1])][((i0+1)%5)] <= m[(1-b[0])][2];  end else begin q[~b[0]][(i0==0?4:i0-1)] <= 3'(d>>2); end end 3: begin q[1'(b)] <= '0; end default: begin ; end endcase end
   if ('1 < '1) begin q[(b==2)][0] <= 3'(m[(b==2)][(b[1]?3:2)] + q[b[0]][(b[1]?2:1)]); q[1][(b[0]?4:0)] <= 3'((^d ? '1 : d0) ^ m[1][(b[1]?3:2)]); end
   for (int i2=0; i2<5; i2++) begin if (c==1) begin q[0][((i2+1)%5)][2:1] <= m[(b[0]^c[1])][(i2==0?4:i2-1)];  end if (b!=0) begin q[1][i2] <= '0;  end if (^d) begin if (b!=0) begin q[(1-b[0])][i2] <= 3'(m[(b[0]^c[1])][(b[1]?4:4)] & (b!=0 ? m[0][i2] : '1));  end q[(b==2)][4][2:1] <= d0; end else begin case (c[1:0]) 0: begin q[(c[0]?1:0)][(b[0]?4:0)] <= f((en ? 3'(d>>1) : m[~b[0]][(c%5)]), 3'(q[(b[0]^c[1])][4] | m[~b[0]][((i2+4)%5)])); end 1,2: begin q[(b==2)][i2] <= 3'('0 & 3'(3'(d>>i2) - q[(c[0]?1:0)][((i2+b[0])%5)])); end default: begin q[b[0]][(b[1]?0:1)][1] <= 3'(d>>2); end endcase end end end
always_latch if (en) begin  for (int bb=0; bb<2; bb++) for (int i0=0; i0<5; i0++) begin l[(c[0]?1:0)][(b[1]?1:3)] = n[bb][i0]; t(b[0], m[bb][i0], l); end
   for (int bb=0; bb<2; bb++) for (int i1=0; i1<5; i1++) begin t(b[0], m[bb][(i1==0?4:i1-1)], l); end end
assign o0=m; assign o1=n; assign o2=q; assign o3=l;
assign o4 = m[(1-b[0])][(b[0]?4:0)] ^ n[b[0]][4]; assign o5 = q[(1-b[0])][(b[0]?4:0)] + l[b[0]][(c%5)];
endmodule


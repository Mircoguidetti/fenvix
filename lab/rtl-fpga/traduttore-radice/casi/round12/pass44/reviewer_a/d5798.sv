module t(input clk, rst, en, input [1:0] b, input [2:0] c, input [7:0] d, input logic [2:0] d0, d1, output logic [17:0] o0,o1,o2,o3, output logic [2:0] o4,o5);
logic [22:5] m;
logic [22:5] n;
logic [22:5] q;
logic [22:5] l;
wire [8:0] w = 9'({d,d1,d0,d});
function automatic logic [2:0] f(input logic [2:0] x, y); f = x ^ 3'(y>>1); endfunction
task automatic t(input logic bk, input logic [2:0] v, inout logic [22:5] z); z[5+((bk)*3+(0))*3 +: 3] = v; if (v[0]) z[5+((!bk)*3+(2))*3 +: 3] = v ^ z[5+((bk)*3+(0))*3 +: 3]; endtask
always_comb begin n = m;
   for (int i0=0; i0<3; i0++) begin n[5+((b[0])*3+((2-i0)))*3 +: 3] = 3'(d1 - q[5+((~b[0])*3+((2-i0)))*3 +: 3]); n[5+(((b==2))*3+((2-i0)))*3 +: 3] = q[5+((~b[0])*3+((i0==0?2:i0-1)))*3 +: 3]; end
   for (int i1=2; i1>=0; i1--) begin n[5+((b[0])*3+(((i1+b[0])%3)))*3 +: 3] = 3'(3'(m[5+(((b==2))*3+(((i1+1)%3)))*3 +: 3] + n[5+((~b[0])*3+(i1))*3 +: 3]) - 3'(d>>c[1:0])); end
   if (c==1) begin case (b) 0: begin n[5+(((b==2))*3+(2))*3 +: 3] = m[5+((0)*3+(1))*3 +: 3]; end 3: begin n[5+((1)*3+((b[1]?1:0)))*3 +: 3] = (d[b] ? n[5+((1)*3+(2))*3 +: 3] : 3'(q[5+((1'(b))*3+(2))*3 +: 3] ^ n[5+((0)*3+((c%3)))*3 +: 3])); end default: begin n[5+((1)*3+((c%3)))*3 +: 3] = 3'(d>>2); end endcase n[5+((1)*3+((b[0]?2:0)))*3 +: 3] = f(3'('0 + n[5+(((1-b[0]))*3+(2))*3 +: 3]), f(n[5+((~b[0])*3+((b[1]?0:1)))*3 +: 3], '1)); end end
always_ff @(posedge clk) m <= n;
always_ff @(posedge clk) begin q = n;
   if (^d) begin if (3'(d>>c[1:0]) > m[5+(((b==2))*3+((b[1]?0:0)))*3 +: 3]) begin q[5+((1)*3+((c%3)))*3 +: 3] = 3'(3'(q[5+((b[0])*3+((b[0]?2:0)))*3 +: 3] + m[5+(((1-b[0]))*3+((b[0]?2:0)))*3 +: 3]) + f(q[5+((0)*3+(2))*3 +: 3], 3'(d>>c[1:0])));  end else begin q[5+((0)*3+(2))*3 +: 3] = 3'(d>>1); end  end else begin q[5+((1)*3+(2))*3 +: 3] = 3'(3'(3'(d>>2) + m[5+((0)*3+(2))*3 +: 3]) ^ 3'(d>>1)); end end
always_latch if (en) begin  l[5+((1)*3+((b[0]?2:0)))*3 +: 3] = 3'('1 - m[5+(((1-b[0]))*3+((b[1]?1:1)))*3 +: 3]);
   for (int i1=0; i1<3; i1++) begin if (^d) begin if (|d0) break;  end l[5+((b[0])*3+(((i1+1)%3)))*3 +: 3] = 3'(d>>i1); end
   for (int i2=0; i2<3; i2++) begin case (b) 0: begin l[5+((~b[0])*3+(i2))*3 +: 3] = 3'(m[5+((~b[0])*3+(i2))*3 +: 3] | (en ? m[5+(((b[0]^c[1]))*3+(0))*3 +: 3] : n[5+((0)*3+((c%3)))*3 +: 3])); end 1,2: begin if (c[0]) begin t(b[0], 3'('0 & n[5+(((c[0]?1:0))*3+(i2))*3 +: 3]), l);  end end default: begin l[5+((1)*3+(((i2+b[0])%3)))*3 +: 3] = 3'(3'(d>>i2) ^ 3'(m[5+((1)*3+(((i2+b[0])%3)))*3 +: 3] - 3'(d>>c[1:0]))); end endcase end end
assign o0=m; assign o1=n; assign o2=q; assign o3=l;
assign o4 = m[5+((!b[0])*3+((b[1]?2:0)))*3 +: 3] ^ n[5+((!b[0])*3+((c%3)))*3 +: 3]; assign o5 = q[5+((1'(b))*3+(2))*3 +: 3] + l[5+((b[0])*3+((b[1]?2:1)))*3 +: 3];
endmodule


module t(input clk, input [95:0] a,b, input [6:0] s, input c, output logic [95:0] y,e,y1,e1,y2,e2,y3,e3);
always_ff @(posedge clk) begin y[s[6:2]*3+:3]<=b[2:0]; y1[s]<=c; end always_ff @(posedge clk) begin for(int i=0;i<3;i++) if (s[6:2]*3+i<96) e[s[6:2]*3+i]<=b[i]; if (s<96) e1[s]<=c; end
wire signed [70:0] q=a; assign y2=q%$signed(b[66:0]); wire [70:0] aq=q[70]?-q:q; wire [70:0] ab=b[66]?-{{4{b[66]}},b[66:0]}:b[66:0]; wire [70:0] r=ab==0?0:aq%ab; wire signed [70:0] rs=q[70]?-r:r; assign e2=rs;
assign y3=$countones(a)+$clog2(a)+(a?1:2)+(^b); always_comb begin e3=0; for(int i=0;i<96;i++) e3+=a[i]; for (int i=0;i<96;i++) if ((96'd1<<i)<a) e3+=1; e3+=(a!=0)?1:2; for(int i=0;i<96;i++) e3^=0; if (^b) e3+=1; end
endmodule

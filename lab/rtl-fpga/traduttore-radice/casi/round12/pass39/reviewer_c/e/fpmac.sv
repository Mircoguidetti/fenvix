// fp16 fused MAC with subnormal, sticky, long alignment, signed two's complement
module fpmac(input clk, input rst, input v, input clr, input [15:0] a,b, output logic [15:0] z, output logic zv);
 logic signed [79:0] acc; logic [21:0] mp; logic [5:0] ex; logic s1,v1,c1; logic signed [79:0] al;
 wire [10:0] ma={|a[14:10],a[9:0]}, mb={|b[14:10],b[9:0]}; wire [4:0] ea=a[14:10]?a[14:10]:5'd1, eb=b[14:10]?b[14:10]:5'd1;
 always_ff @(posedge clk) begin mp<=ma*mb; ex<=ea+eb-6'd2; s1<=a[15]^b[15]; v1<=v&~rst; c1<=clr; end
 always_comb begin al={58'b0,mp}<<ex; if (s1) al=-al; end
 always_ff @(posedge clk) if (rst) acc<='0; else if (v1) acc<= (c1?80'sd0:acc)+al;
 logic [79:0] ab; logic [6:0] lz; logic [79:0] nm; logic [5:0] e2; logic f;
 always_comb begin ab=acc[79]?-acc:acc; lz=0; f=0; for (int i=79;i>=0;i--) if (!f) begin if (ab[i]) f=1; else lz=lz+1'b1; end nm=ab<<lz; end
 logic [11:0] r; logic [7:0] ee;
 always_comb begin ee=8'd46-{1'b0,lz}; r={1'b0,nm[79:69]}+(nm[68]&(nm[69]|(|nm[67:0]))); if (r[11]) ee=ee+1; end
 always_ff @(posedge clk) begin zv<=v1; z<= ab==0?16'h0: lz>45 ? {acc[79],5'd0,ab[33:24]} : ee>30?{acc[79],5'h1f,10'h0}:{acc[79],ee[4:0],r[11]?r[10:1]:r[9:0]}; end
endmodule

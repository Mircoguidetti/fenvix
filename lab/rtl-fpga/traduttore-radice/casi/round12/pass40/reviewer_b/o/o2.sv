// posit-like / bf16 dot with alignment to max exponent, 8 lanes, signed two's complement mantissas
module o2 #(parameter N=8)(input clk, rst, v, input [N-1:0][15:0] a, b, output logic [31:0] y, output logic yv);
 logic [N-1:0][8:0] ex; logic [N-1:0][15:0] mp; logic [N-1:0] sg; logic [8:0] mxe; logic signed [N-1:0][33:0] al; logic signed [38:0] sm; logic v1; logic [8:0] e1; logic signed [38:0] s1;
 always_comb begin mxe=0; for (int i=0;i<N;i++) begin sg[i]=a[i][15]^b[i][15]; ex[i]=(|a[i][14:7]&&|b[i][14:7])?9'(a[i][14:7])+9'(b[i][14:7]):9'd0; mp[i]=ex[i]!=0?{1'b1,a[i][6:0]}*{1'b1,b[i][6:0]}:16'd0; if (ex[i]>mxe) mxe=ex[i]; end
  sm='0; for (int i=0;i<N;i++) begin automatic logic [8:0] d=mxe-ex[i]; automatic logic [32:0] w= d>32?33'd0:({mp[i],17'd0}>>d); al[i]=sg[i]?-$signed({1'b0,w}):$signed({1'b0,w}); sm+=39'($signed(al[i])); end end
 always_ff @(posedge clk) begin v1<=v&~rst; s1<=sm; e1<=mxe; end
 logic [38:0] mg; logic [5:0] lz; logic [38:0] nm; logic signed [10:0] fe; always_comb begin mg=s1[38]?-s1:s1; lz=6'd39; for (int i=0;i<39;i++) if (mg[i]) lz=6'(38-i); nm=mg<<lz; fe=$signed({2'b0,e1})-11'sd127+11'sd7-$signed({5'b0,lz}); end
 always_ff @(posedge clk) if (rst) begin y<=0; yv<=0; end else begin yv<=v1; if (v1) y<= mg==0||fe<=0?{s1[38],31'd0}:fe>=255?{s1[38],8'hff,23'd0}:{s1[38],fe[7:0],nm[37:15]}; end
endmodule

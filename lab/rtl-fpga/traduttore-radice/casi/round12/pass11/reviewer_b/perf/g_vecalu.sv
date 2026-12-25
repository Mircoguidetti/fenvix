// top=t
module t #(VL=512)(input clk, input [2:0] op, input [1:0] sew, input [VL-1:0] a,b, input [VL/8-1:0] m, output logic [VL-1:0] q, output logic [63:0] red); logic [VL-1:0] r;
 always_comb begin r=a; case (sew) 0: for (int i=0;i<VL/8;i++) if (m[i]) case(op) 0: r[8*i+:8]=a[8*i+:8]+b[8*i+:8]; 1: r[8*i+:8]=a[8*i+:8]-b[8*i+:8]; 2: r[8*i+:8]=$signed(a[8*i+:8])<$signed(b[8*i+:8])?a[8*i+:8]:b[8*i+:8]; 3: r[8*i+:8]=a[8*i+:8]>>b[8*i+:3]; default: r[8*i+:8]=a[8*i+:8]^b[8*i+:8]; endcase
  1: for (int i=0;i<VL/16;i++) if (m[i]) case(op) 0: r[16*i+:16]=a[16*i+:16]+b[16*i+:16]; 1: r[16*i+:16]=a[16*i+:16]-b[16*i+:16]; default: r[16*i+:16]=a[16*i+:16]*b[16*i+:16]; endcase 2: for (int i=0;i<VL/32;i++) if (m[i]) r[32*i+:32]=a[32*i+:32]+b[32*i+:32]; default: for (int i=0;i<VL/64;i++) if (m[i]) r[64*i+:64]=a[64*i+:64]<<b[64*i+:6]; endcase end
 always_ff @(posedge clk) begin logic [63:0] x; x=0; for (int i=0;i<VL/8;i++) x+=a[8*i+:8]; red<=x; q<=r; end endmodule

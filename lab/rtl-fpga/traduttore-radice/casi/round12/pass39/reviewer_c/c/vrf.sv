// vector register file 1024 bits, masks per element, SEW dependent alu, reduction
module vrf(input clk, input rst, input [1:0] sew, input [2:0] op, input [2:0] vs1, vs2, vd, input we, input vm, input [127:0] ld, input ldw, input [1:0] ls, output logic [31:0] red, output logic [15:0] v0o);
 logic [511:0] v [8]; logic [511:0] a,b,r; logic [63:0] be;
 always_comb begin a=v[vs1]; b=v[vs2]; r='0;
  case (sew) 0: for (int i=0;i<64;i++) r[i*8+:8]=f8(a[i*8+:8],b[i*8+:8]); 1: for (int i=0;i<32;i++) r[i*16+:16]=f16(a[i*16+:16],b[i*16+:16]); default: for (int i=0;i<16;i++) r[i*32+:32]=f32(a[i*32+:32],b[i*32+:32]); endcase
  for (int i=0;i<64;i++) be[i]= vm | v[0][i>>sew]; end
 function automatic [7:0] f8(input [7:0] x,y); case(op)  0: f8=x+y;1: f8=x-y;2: f8=x&y;3: f8=($signed(x)<$signed(y))?x:y;4: f8=x<<y[2:0];5: f8=$signed(x)>>>y[2:0];6: f8=({1'b0,x}+y)>255 ? 8'hff:x+y;default: f8=y;endcase endfunction
 function automatic [15:0] f16(input [15:0] x,y); case(op)  0: f16=x+y;1: f16=x-y;2: f16=x&y;3: f16=($signed(x)<$signed(y))?x:y;4: f16=x<<y[3:0];5: f16=$signed(x)>>>y[3:0];6: f16=({1'b0,x}+y)>16'hffff ? 16'hffff:x+y;default: f16=y;endcase endfunction
 function automatic [31:0] f32(input [31:0] x,y); case(op)  0: f32=x+y;1: f32=x-y;2: f32=x&y;3: f32=($signed(x)<$signed(y))?x:y;4: f32=x<<y[4:0];5: f32=$signed(x)>>>y[4:0];6: f32=(33'(x)+y)>33'hffffffff ? '1:x+y;default: f32=y;endcase endfunction
 always_ff @(posedge clk) if (we) begin for (int i=0;i<64;i++) if (be[i]) v[vd][i*8+:8]<=r[i*8+:8]; end else if (ldw) v[vd][ls*128+:128]<=ld;
 always_ff @(posedge clk) if (rst) red<=0; else begin automatic logic [31:0] s=0; for (int i=0;i<16;i++) s+=r[i*32+:32]; red<=s; end
 assign v0o=v[0][15:0];
endmodule

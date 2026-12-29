// quantized activation unit: relu, leaky, gelu lut, per channel scale; signed shift with rounding; packed 2 lanes in one dsp
module e05(input clk, input [1:0] mode, input signed [31:0] acc, input [30:0] mult, input signed [5:0] shift, input signed [7:0] zp, output logic signed [7:0] y, input signed [7:0] a0,a1,b, output logic signed [15:0] p0,p1);
 logic signed [63:0] ab, r; logic signed [31:0] hi, sc; logic signed [32:0] z; wire signed [31:0] pre = shift>0 ? acc<<<shift : acc; wire [5:0] rs = shift<0 ? -shift : 0;
 always_comb begin ab=pre*$signed({1'b0,mult}); r=ab+(ab>=0?64'sd1<<30:64'sd1-(64'sd1<<30)); hi=32'(r/64'sd2147483648); begin logic signed [31:0] mk, rem, th; mk=(32'sd1<<rs)-1; rem=hi&mk; th=(mk>>>1)+(hi<0); sc=(hi>>>rs)+(rem>th); end z=33'(sc)+zp;
  unique case(mode) 0:; 1: if (z<zp) z=zp; 2: if (z<zp) z=zp+((z-zp)>>>3); 3: z=z>zp+6?zp+6:z<zp?zp:z; endcase end
 always_ff @(posedge clk) y <= z>127?127:z<-128?-128:z[7:0];
 logic signed [26:0] pk; logic signed [47:0] pr; always_comb begin pk=(27'(a1)<<<18)+27'(a0); pr=pk*b; p0=pr[15:0]; p1=pr[33:18]+pr[17]; end
endmodule

// top=t clocks=clk=2
module t(input clk, input signed [15:0] re, im, wr, wi, input v, input [1:0] m, output logic signed [15:0] xr, xi, output logic signed [31:0] mac, output logic ovf, output logic [15:0] lg, output logic signed [15:0] ln); // complex mult, rounding, saturation, floating style log
 logic signed [31:0] p0,p1,p2,p3; logic signed [32:0] s0,s1; always_ff @(posedge clk) begin p0<=re*wr; p1<=im*wi; p2<=re*wi; p3<=im*wr; s0<=33'(p0)-p1; s1<=33'(p2)+p3; xr<=16'((s0+33'sd16384)>>>15); xi<=s1[30:15]+16'(s1[14]&(|s1[13:0]|s1[15])); end
 function automatic logic signed [31:0] satadd(input logic signed [31:0] a,b, output logic o); logic signed [32:0] t; t=a+b; o=t[32]!=t[31]; return o?(t[32]?32'sh80000000:32'sh7fffffff):t[31:0]; endfunction always_ff @(posedge clk) begin logic o; mac<=satadd(mac,p0>>>m,o); ovf<=o; end
 always_comb begin lg='0; for (int i=0;i<16;i++) if (re[i]) lg={4'(i),12'(({re,12'b0}<<(16-i))>>16)}; ln=re/16'sd7-im%16'sd5; end endmodule

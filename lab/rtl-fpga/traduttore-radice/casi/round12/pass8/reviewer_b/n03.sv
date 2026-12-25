module t(input clk, input [31:0] w, x, input s, output q, output q2, output [31:0] z, output logic [32:0] z2);
 wire [31:0] ww = s ? '1 : w;
 assign q = {31'b0,&ww} < ~{31'b0,(x<ww)};
 assign q2 = {31'b0,x==ww} > ~{31'b0,(x[3:0]<ww[3:0])};
 assign z = ~{31'b0,(x<ww)} >> 1;
 always_ff @(posedge clk) z2 <= 33'(~{31'b0,(x<ww)}) + 33'(ww);
endmodule

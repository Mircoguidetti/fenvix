module lane #(parameter ID=0)(input logic clk, rst_n, input logic v, input logic [31:0] a,b,c, input logic [2:0] op, output logic [31:0] y, output logic vo);
 logic [2:0] o1,o2; logic v1,v2; logic signed [63:0] p; logic [31:0] c1; logic signed [32:0] s; logic [5:0] lz; logic [31:0] s2;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v1,v2,vo}<='0; else {vo,v2,v1}<={v2,v1,v};
 always_ff @(posedge clk) begin if (v) begin p<=$signed(a)*$signed(b); c1<=c; o1<=op; end if (v1) begin s<=33'(p>>>16)+$signed(c1); o2<=o1; end if (v2) unique case (o2) 0: y<=s[31:0]; 1: y<=s[32]!=s[31]?{s[32],{31{~s[32]}}}:s[31:0]; 2: y<=s2; 3: y<={26'b0,lz}; 4: y<=s[31:0]&c1; 5: y<=ID; default: y<='0; endcase end
 always_comb begin lz=32; for (int i=0;i<32;i++) if (s[i]) lz=31-i; s2=s[31:0]<<lz; end endmodule
module t2 #(parameter L=128)(input logic clk,rst_n,input logic [L-1:0] v,input logic [L-1:0][31:0] a,b,c,input logic [2:0] op,output logic [L-1:0][31:0] y,output logic [L-1:0] vo);
 for (genvar i=0;i<L;i++) begin:g lane #(i) u(.clk,.rst_n,.v(v[i]),.a(a[i]),.b(b[i]),.c(c[i]),.op,.y(y[i]),.vo(vo[i])); end endmodule

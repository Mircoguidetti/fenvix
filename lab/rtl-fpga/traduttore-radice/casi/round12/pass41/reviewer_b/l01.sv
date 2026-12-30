// vector that depends on itself across modules, prefix tree in array, latch bank, memory on derived clock
module l01c(input logic a,b,ci, output logic s,co); assign s=a^b^ci; assign co=(a&b)|(ci&(a^b)); endmodule
module l01(input logic clk, en, input logic [7:0] a,b, input logic [2:0] wa, ra, input logic [2:0] ea, output logic [8:0] s, output logic [7:0] pg, output logic [7:0] q, output logic [7:0] lq, output logic [3:0] mx);
 logic [8:0] c; assign c[0]=en; for (genvar i=0;i<8;i++) l01c u(.a(a[i]),.b(b[i]),.ci(c[i]),.s(s[i]),.co(c[i+1])); assign s[8]=c[8];
 logic [7:0] tr [4]; assign tr[0]=a&b; for (genvar l=1;l<4;l++) for (genvar i=0;i<8;i++) assign tr[l][i] = i >= (1<<(l-1)) ? tr[l-1][i] | tr[l-1][i-(1<<(l-1))] : tr[l-1][i]; assign pg=tr[3];
 logic ck2; always_ff @(posedge clk) ck2 <= ~ck2; logic [7:0] m [8]; always_ff @(posedge ck2) if (en) m[wa] <= a ^ b; assign q = m[ra];
 logic [7:0] lt [8]; for (genvar i=0;i<8;i++) always_latch if (!clk && ea==i) lt[i] = b; assign lq = lt[ra];
 logic [3:0] n [7]; for (genvar i=0;i<4;i++) assign n[i+3] = a[i] ? 4'(b[i*2 +: 2]) : 4'd9; for (genvar i=0;i<3;i++) assign n[i] = n[2*i+1] > n[2*i+2] ? n[2*i+1] : n[2*i+2]; assign mx = n[0];
endmodule

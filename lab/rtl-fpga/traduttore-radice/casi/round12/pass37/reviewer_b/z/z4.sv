// wide valid scoreboard: many processes on one packed vector by generate + one bit by variable; struct field writes by two processes
typedef struct packed {logic [7:0] a; logic [3:0] b; logic v;} zt;
module z4(input clk,rst,input [7:0] s,c,input [2:0] k,input kv,input [7:0] d,output zt [3:0] e,output logic [7:0] vl,output logic [31:0] cnt[2]);
 for(genvar i=0;i<8;i++) always_ff @(posedge clk) if(rst) vl[i]<=0; else if(c[i]) vl[i]<=0; else if(s[i]||(kv&&k==i)) vl[i]<=1;
 for(genvar i=0;i<4;i++) begin always_ff @(posedge clk) e[i].a<=d+i; always_ff @(posedge clk) if(s[i]) e[i].b<=e[(i+1)%4].a[3:0]; always_ff @(posedge clk or posedge rst) if(rst) e[i].v<=0; else e[i].v<=vl[i]; end
 for(genvar i=0;i<2;i++) always_ff @(posedge clk) if(rst) cnt[i]<=0; else cnt[i]<=cnt[i]+$countones(vl[i*4+:4])+cnt[1-i][3:0];
endmodule

module r1(input logic clk, rst_n, set, input logic [7:0] x, output logic [7:0] y, output logic b); // reset sync + soft reset, struct split
 typedef struct packed {logic [1:0] sy; logic rn; logic [7:0] d; logic bz;} t; t s; assign s.rn = s.sy[1] & ~set; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s.sy<=0; else s.sy<={s.sy[0],1'b1}; wire rn=s.rn; always_ff @(posedge clk or negedge rn) if (!rn) s.d<=0; else s.d<=s.d+x; assign s.bz=|s.d; assign y=s.d, b=s.bz; endmodule
module r2(input logic clk, rst_n, input logic [7:0] x, output logic [15:0] y); // wide+narrow, function local ++
 logic [3:0][15:0] a; assign a[0]={8'd0,x}; function automatic logic [15:0] f(input logic [15:0] v); int n; for (int i=0;i<16;i++) if (v[i]) n++; return 16'(n); endfunction always_ff @(posedge clk) begin a[1]<=a[0]+f(a[0]); a[3]<=a[2]; end assign a[2]=f(a[1])*a[1]; assign y=a[3]; endmodule
module r3(input logic clk, input logic [3:0] we, input logic [7:0] x, output logic [31:0] y); // lanes: some wires, some regs, all moving reads
 logic [7:0] l [0:7]; for (genvar i=0;i<4;i++) begin assign l[i]=x+i; always_ff @(posedge clk) if (we[i]) l[4+i]<=l[(i+1)%4]^l[4+(i+3)%4]; end always_comb for (int i=0;i<4;i++) y[8*i+:8]=l[{we[i],2'(i)}]; endmodule
module r4(input logic clk, clk2, input logic [7:0] x, output logic [7:0] y); // latch on the other phase read by registers
 logic [7:0] p [0:3]; assign p[0]=x; always_ff @(posedge clk) p[1]<=p[0]; always_ff @(negedge clk) p[2]<=p[1]; always_ff @(posedge clk2) p[3]<=p[2]+p[1]+p[0]; assign y=p[3]; endmodule

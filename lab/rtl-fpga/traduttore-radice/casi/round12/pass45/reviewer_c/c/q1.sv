// top q1a
// top q1b
// top q1c
// top q1d
// top q1e
// top q1f
// top q1g
// top q1h
// top q1i
// clocks and resets as different teams write them
module q1a(input logic clk_i, input logic rst_ni, input logic [1:0] div, input logic en, input logic [3:0] d, output logic [3:0] q, output logic c_o); // glitch free mux of divided clocks
 logic [2:0] c; always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) c<=0; else c<=c+1; logic s0,s1,s0n,s1n; wire c0=clk_i, c1=c[1];
 always_ff @(posedge c0 or negedge rst_ni) if (!rst_ni) s0<=0; else s0<=~div[0]&~s1n; always_ff @(negedge c0 or negedge rst_ni) if (!rst_ni) s0n<=0; else s0n<=s0;
 always_ff @(posedge c1 or negedge rst_ni) if (!rst_ni) s1<=0; else s1<=div[0]&~s0n; always_ff @(negedge c1 or negedge rst_ni) if (!rst_ni) s1n<=0; else s1n<=s1;
 assign c_o=(c0&s0n)|(c1&s1n); always_ff @(posedge c_o or negedge rst_ni) if (!rst_ni) q<=0; else if (en) q<=q+d; endmodule
module q1b(input logic clk,por_n,sw,wd, input logic [7:0] d, output logic [7:0] q, output logic [3:0] st, output logic rn); // reset tree: stretch counter makes the reset of the rest
 logic [2:0] c; logic r; always_ff @(posedge clk or negedge por_n) if (!por_n) begin c<=0; r<=0; end else if (sw|wd) begin c<=0; r<=0; end else if (&c) r<=1; else c<=c+1; assign rn=r; for (genvar i=0;i<4;i++) begin logic [i:0] s; always_ff @(posedge clk or negedge r) if (!r) s<='0; else s<=(i+1)'({s,1'b1}); assign st[i]=s[i]; end always_ff @(posedge clk or negedge st[3]) if (!st[3]) q<=8'h5a; else q<=q^d; endmodule
module q1c(input logic clk,rst_n, input logic [3:0] en, input logic [3:0][7:0] d, output logic [3:0][7:0] q); // gated clocks in a packed vector, latch vector
 logic [3:0] l,g; always_latch if (~clk) l=en; assign g=l&{4{clk}}; for (genvar i=0;i<4;i++) always_ff @(posedge g[i], negedge rst_n) if (~rst_n) q[i]<=i; else q[i]<=d[i]+(i>0?q[(i+3)%4]:8'd0); endmodule
module q1d(input logic clk,rst_n, input logic v, input logic [7:0] d, output logic [7:0] q, output logic t); // pulse sync between a clock and its half
 logic h; always_ff @(posedge clk or negedge rst_n) if (!rst_n) h<=0; else h<=~h; logic a; logic [2:0] b; always_ff @(posedge clk or negedge rst_n) if (!rst_n) a<=0; else if (v) a<=~a; always_ff @(posedge h or negedge rst_n) if (!rst_n) b<=0; else b<={b[1:0],a}; assign t=b[2]^b[1]; always_ff @(posedge h) if (t) q<=d; endmodule
module q1e(input logic clk,rst_n,sel,tck, input logic [3:0] d, output logic [3:0] q,p); wire c=sel?tck:clk; always_ff @(posedge c or negedge rst_n) if (!rst_n) q<='0; else q<={q[2:0],d[0]}; always_ff @(negedge c) p<=q; endmodule
module q1f(input logic clk,rst, input logic [3:0] d, output logic [3:0] a,b,c); // mixed resets
 always_ff @(posedge clk) if (rst) a<=0; else a<=d; always_ff @(posedge clk or posedge rst) if (rst) b<=4'hf; else b<=a; wire rn=~rst; always_ff @(posedge clk or negedge rn) if (!rn) c<=0; else c<=b+c; endmodule
module q1g(input wire clk,rst_n, input wire [7:0] d, output reg [7:0] q, output wire bz); // power gating with isolation & retention
 reg [7:0] sh; reg [1:0] s; wire iso=s!=0; always @(posedge clk or negedge rst_n) if (!rst_n) s<=0; else s<=s==0&&d==(8'hff)?1:s==1?2:s==2&&d[0]?3:s==3?0:s; reg [7:0] r; wire prn=rst_n&~(s==2); always @(posedge clk or negedge prn) if (!prn) r<=0; else if (s==3) r<=sh; else if (s==0) r<=r+d; always @(posedge clk) if (s==1) sh<=r; always @* q=iso?8'h0:r; assign bz=|s; endmodule
module q1h(input logic clk,rst_n, input logic [1:0] m, output logic [7:0] n0,n1); // clock enable pulses at fractional rate, both edges of the enable used
 logic [4:0] f; logic co; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {co,f}<='0; else {co,f}<=f+{1'b0,m,2'b01,1'b0}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) n0<=0; else if (co) n0<=n0+1; always_ff @(posedge co or negedge rst_n) if (!rst_n) n1<=0; else n1<=n1+1; endmodule
module q1i(input logic clk, input logic tms,tdi,trst_n, output logic tdo, output logic [3:0] ir, output logic [15:0] st); // TAP, one hot, tdo on the falling edge
 typedef enum logic [3:0] {TLR,RTI,SDR,CDR,SHDR,E1D,PDR,E2D,UDR,SIR,CIR,SHIR,E1I,PIR,E2I,UIR} t; t s; localparam t NX [16][2]='{'{RTI,TLR},'{RTI,SDR},'{CDR,SIR},'{SHDR,E1D},'{SHDR,E1D},'{PDR,UDR},'{PDR,E2D},'{SHDR,UDR},'{RTI,SDR},'{CIR,TLR},'{SHIR,E1I},'{SHIR,E1I},'{PIR,UIR},'{PIR,E2I},'{SHIR,UIR},'{RTI,SDR}}; logic [3:0] sr; logic [7:0] dr;
 always_ff @(posedge clk or negedge trst_n) if (!trst_n) s<=TLR; else s<=NX[s][tms]; always_ff @(posedge clk) unique case (s) CIR: sr<=4'b0101; SHIR: sr<={tdi,sr[3:1]}; CDR: dr<=8'ha5; SHDR: dr<={tdi,dr[7:1]}; default: ; endcase
 always_ff @(negedge clk or negedge trst_n) if (!trst_n) begin ir<='1; tdo<=0; end else begin if (s==UIR) ir<=sr; tdo<= s==SHIR?sr[0]:dr[0]; end always_comb begin st='0; st[s]=1; end endmodule

//// jtag tck=6@1,clk=2
module jtag(input tck, tms, tdi, trst_n, output reg tdo, input clk, rst_n, output reg [7:0] cfg); reg [3:0] s; reg [3:0] ir, irs; reg [7:0] dr, hold; reg upd, u1, u2; always @(posedge tck or negedge trst_n) if (!trst_n) s<=15; else case (s) 15: s<=tms?15:12; 12: s<=tms?7:12; 7: s<=tms?4:6; 6: s<=tms?1:2; 2: s<=tms?1:2; 1: s<=tms?5:3; 3: s<=tms?0:3; 0: s<=tms?5:2; 5: s<=tms?7:12; 4: s<=tms?15:14; 14: s<=tms?9:10; 10: s<=tms?9:10; 9: s<=tms?13:11; 11: s<=tms?8:11; 8: s<=tms?13:10; 13: s<=tms?7:12; endcase
 always @(posedge tck) begin if (s==14) irs<=1; else if (s==10) irs<={tdi,irs[3:1]}; if (s==6) dr<=hold; else if (s==2) dr<={tdi,dr[7:1]}; end always @(negedge tck or negedge trst_n) if (!trst_n) begin ir<=1; tdo<=0; hold<=0; upd<=0; end else begin if (s==13) ir<=irs; if (s==5 && ir==2) begin hold<=dr; upd<=~upd; end tdo <= s==10 ? irs[0] : ir==2 ? dr[0] : 0; end always @(posedge clk or negedge rst_n) if (!rst_n) begin u1<=0;u2<=0;cfg<=0; end else begin u1<=upd; u2<=u1; if (u1^u2) cfg<=hold; end endmodule
//// ddrout
module ddrout(input clk, rst_n, input [3:0] a, b, output [3:0] q, output ck_o); reg [3:0] r, f; always @(posedge clk or negedge rst_n) if (!rst_n) begin r<=0; f<=0; end else begin r<=a; f<=b; end reg [3:0] f2; always @(negedge clk) f2<=f; assign q = clk ? r : f2; assign ck_o = ~clk; endmodule
//// strdbg
module strdbg(input clk, rst, output reg [1:0] s); typedef enum logic [1:0] {IDLE, RUN, HOLD} st_t; st_t st; string nm; always_comb nm = st.name(); always_ff @(posedge clk) begin if (rst) st<=IDLE; else st <= st==HOLD ? IDLE : st.next(); $display("%t %s %s", $time, st.name(), nm); end assign s = st; endmodule
//// strdbg2
module strdbg2(input clk, rst, output reg [1:0] s); string nm; always @* case (s) 0: nm = "idle"; 1: nm="run"; default: nm="x"; endcase always_ff @(posedge clk) begin if (rst) s<=0; else s <= s+1; end endmodule
//// plusarg
module plusarg(input clk, input [3:0] d, output reg [3:0] q); reg v; initial begin v = 0; if ($test$plusargs("verbose")) v = 1; end always @(posedge clk) begin q <= d; if (v) $display("q"); end endmodule
//// timev
module timev(input clk, input [3:0] d, output reg [3:0] q); time t0; always @(posedge clk) begin q <= d; t0 <= $time; if ($time > 100) $display("late %t", t0); end endmodule
//// cyc
module cyc(input clk, input [3:0] d, output reg [3:0] q); integer cyc = 0; always @(posedge clk) begin cyc <= cyc + 1; q <= d; if (cyc == 10) begin $write("*-* All Finished *-*\n"); $finish; end end endmodule
//// immass
module immass(input clk, rst, input [3:0] d, output reg [3:0] q); always @(posedge clk) begin q <= d; assert (d != 15) else $error("bad"); assume (q<16); end property p; @(posedge clk) disable iff (rst) d[0] |=> q[0]; endproperty assert property (p); cover property (@(posedge clk) d==3); final $display("end"); endmodule
//// urand
module urand(input clk, input [3:0] d, output reg [3:0] q); always @(posedge clk) begin q <= d; if ($urandom % 100 == 0) $display("lucky"); end endmodule
//// memrst
module memrst(input clk, rst, we, input [11:0] a, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:4095]; integer i; always @(posedge clk) begin if (rst) for (i=0;i<4096;i=i+1) m[i] <= 0; else if (we) m[a] <= d; q <= m[a]; end endmodule
//// rombig
module rombig(input clk, input [12:0] a, output reg [15:0] q); reg [15:0] m [0:8191]; integer i; initial for (i=0;i<8192;i=i+1) m[i] = i*7; always @(posedge clk) q <= m[a]; endmodule
//// ramini
module ramini(input clk, we, input [12:0] a, input [15:0] d, output reg [15:0] q); reg [15:0] m [0:8191]; integer i; initial for (i=0;i<8192;i=i+1) m[i] = 0; always @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
//// eightport
module eightport(input clk, input [7:0] we, input [31:0] wa, input [63:0] wd, input [3:0] ra, output [7:0] q); reg [7:0] m [0:15]; integer i; always @(posedge clk) for (i=0;i<8;i=i+1) if (we[i]) m[wa[i*4+:4]] <= wd[i*8+:8]; assign q = m[ra]; endmodule
//// unparr
module unparr(input clk, input [7:0] d [0:3], input [1:0] s, output [7:0] o [0:3], output [31:0] f); logic [7:0] r [0:3]; always_ff @(posedge clk) r <= d; assign o = r; assign f = {>>{r}}; endmodule
//// unpstr2
module unpstr2(input clk, rst, input [7:0] a, output [7:0] o); typedef struct { logic [7:0] x; logic [3:0] c; } t; t r [0:1]; always_ff @(posedge clk) if (rst) r[0] <= '{8'd0, 4'd0}; else begin r[0].x <= a; r[1] <= r[0]; end assign o = r[1].x; endmodule
//// mulcyc
module mulcyc(input clk, rst_n, start, input [31:0] a, b, output reg [63:0] p, output reg done); reg [5:0] c; reg [31:0] ar; wire [32:0] s = p[63:32] + (p[0] ? ar : 0); always @(posedge clk or negedge rst_n) if (!rst_n) begin c<=0; done<=0; p<=0; ar<=0; end else if (start) begin c<=32; ar<=a; p<={32'b0,b}; done<=0; end else if (c!=0) begin p<={s,p[31:1]}; c<=c-1; done<=c==1; end endmodule
//// pllmux clk=2,ref_=6@1
module pllmux(input clk, ref_, byp, rst_n, output co, output reg [5:0] c); reg b1, b2; always @(posedge clk or negedge rst_n) if (!rst_n) {b2,b1}<=3; else {b2,b1}<={b1,byp}; assign co = b2 ? ref_ : clk; reg r1; always @(posedge co or negedge rst_n) if (!rst_n) r1<=0; else r1<=1; always @(posedge co or negedge r1) if (!r1) c<=0; else c<=c+1; endmodule

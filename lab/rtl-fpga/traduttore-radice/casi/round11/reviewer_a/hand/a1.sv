//// uart_tx
module uart_tx #(parameter CLKS=5)(input clk, input rst_n, input start, input [7:0] data, output reg tx, output reg busy, output reg done);
  localparam IDLE=2'd0, STARTB=2'd1, DATA=2'd2, STOPB=2'd3;
  reg [1:0] st; reg [$clog2(CLKS)-1:0] cnt; reg [2:0] bi; reg [7:0] sh;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin st<=IDLE; cnt<=0; bi<=0; tx<=1; busy<=0; done<=0; sh<=0; end
  else begin done<=0;
    case (st)
      IDLE: begin tx<=1; if (start) begin sh<=data; busy<=1; st<=STARTB; cnt<=0; end end
      STARTB: begin tx<=0; if (cnt==CLKS-1) begin cnt<=0; st<=DATA; bi<=0; end else cnt<=cnt+1'b1; end
      DATA: begin tx<=sh[bi]; if (cnt==CLKS-1) begin cnt<=0; if (&bi) st<=STOPB; bi<=bi+1'b1; end else cnt<=cnt+1'b1; end
      STOPB: begin tx<=1; if (cnt==CLKS-1) begin st<=IDLE; busy<=0; done<=1; end else cnt<=cnt+1'b1; end
    endcase end
endmodule
//// afifo wclk=6@1,rclk=4
module afifo #(parameter W=8, A=3)(input wclk, wrst_n, winc, input [W-1:0] wdata, output reg wfull, input rclk, rrst_n, rinc, output [W-1:0] rdata, output reg rempty);
  reg [W-1:0] mem [0:(1<<A)-1]; reg [A:0] wbin, wptr, rbin, rptr, wq1, wq2, rq1, rq2;
  wire [A:0] wbn = wbin + (winc & ~wfull), wgn = (wbn>>1)^wbn, rbn = rbin + (rinc & ~rempty), rgn = (rbn>>1)^rbn;
  assign rdata = mem[rbin[A-1:0]];
  always @(posedge wclk) if (winc && !wfull) mem[wbin[A-1:0]] <= wdata;
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) {wbin,wptr} <= 0; else {wbin,wptr} <= {wbn,wgn};
  always @(posedge rclk or negedge rrst_n) if (!rrst_n) {rbin,rptr} <= 0; else {rbin,rptr} <= {rbn,rgn};
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) {wq2,wq1} <= 0; else {wq2,wq1} <= {wq1,rptr};
  always @(posedge rclk or negedge rrst_n) if (!rrst_n) {rq2,rq1} <= 0; else {rq2,rq1} <= {rq1,wptr};
  always @(posedge rclk or negedge rrst_n) if (!rrst_n) rempty <= 1; else rempty <= rgn == rq2;
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) wfull <= 0; else wfull <= wgn == {~wq2[A:A-1], wq2[A-2:0]};
endmodule
//// latch_rf
module cg(input clk_i, input en_i, input test_en_i, output clk_o); logic e; always_latch if (!clk_i) e = en_i | test_en_i; assign clk_o = e & clk_i; endmodule
module latch_rf(input clk, input rst_n, input test, input [2:0] ra, rb, wa, input we, input [7:0] wd, output [7:0] da, db);
  logic [7:0] mem [8]; logic [7:0] wq; logic clki; logic [7:0] cw, oh; 
  cg cg0(.clk_i(clk), .en_i(we), .test_en_i(test), .clk_o(clki));
  always_ff @(posedge clki or negedge rst_n) if (!rst_n) wq <= '0; else if (we) wq <= wd;
  always_comb for (int i=0;i<8;i++) oh[i] = we && wa == i;
  for (genvar i=1;i<8;i++) begin : g cg c(.clk_i(clki), .en_i(oh[i]), .test_en_i(test), .clk_o(cw[i])); always_latch if (!rst_n) mem[i] = '0; else if (cw[i]) mem[i] = wq; end
  assign mem[0] = '0; assign cw[0]=0; assign da = mem[ra]; assign db = mem[rb];
endmodule
//// latch_mem
module latch_mem(input clk, input we, input [2:0] a, r, input [7:0] d, output [7:0] q); reg [7:0] m [0:7]; always @* if (!clk && we) m[a] = d; assign q = m[r]; endmodule
//// loopvar
module loopvar(input clk, input [2:0] len, input [7:0] d, output reg [7:0] s); integer i; always @(posedge clk) begin s = 0; for (i=0;i<=len;i=i+1) s = s + (d >> i); end endmodule
//// loopvar2
module loopvar2(input clk, input [3:0] len, input [15:0] d, output reg [4:0] s); integer i; always @* begin s = 0; for (i=0;i<16 && i<len;i=i+1) s = s + d[i]; end endmodule
//// whileff
module whileff(input clk, input [7:0] d, output reg [3:0] p); reg [7:0] t; always @(posedge clk) begin t = d; p = 0; while (t != 0) begin p = p + t[0]; t = t >> 1; end end endmodule
//// staticfn
module staticfn(input clk, input en, input [3:0] a, output reg [3:0] q, output [3:0] w);
 function [3:0] f(input [3:0] x); reg [3:0] t; begin if (x[0]) t = x; f = t + 1; end endfunction
 always @(posedge clk) if (en) q <= f(a); assign w = f(a ^ 3); endmodule
//// statictask
module statictask(input clk, input en, input [3:0] a, output reg [3:0] q, r);
 task t(input [3:0] x, output [3:0] y); reg [3:0] acc; begin acc = acc + x; y = acc; end endtask
 always @(posedge clk) begin if (en) t(a, q); t(a+1, r); end endmodule
//// asyncload
module asyncload(input clk, input ld, input rst_n, input [7:0] d, output reg [7:0] q); always @(posedge clk or posedge ld or negedge rst_n) if (!rst_n) q<=0; else if (ld) q<=d; else q<=q+1; endmodule
//// clkmux clka=2,clkb=6@1
module clkmux(input clka, clkb, sel, rst_n, input [3:0] d, output reg [3:0] q, output o);
 reg s1a, s2a, s1b, s2b; always @(posedge clka or negedge rst_n) if (!rst_n) s1a<=0; else s1a <= sel & ~s2b; always @(negedge clka or negedge rst_n) if (!rst_n) s2a<=0; else s2a<=s1a;
 always @(posedge clkb or negedge rst_n) if (!rst_n) s1b<=0; else s1b <= ~sel & ~s2a; always @(negedge clkb or negedge rst_n) if (!rst_n) s2b<=0; else s2b<=s1b;
 wire g = (clka & s2a) | (clkb & s2b); always @(posedge g or negedge rst_n) if (!rst_n) q<=0; else q<=q+d; assign o = q[0]; endmodule
//// spi_slave clk=2
module spi_slave(input clk, input rst, input sclk, input cs_n, input mosi, output reg [7:0] rx, output reg v, output miso); reg [2:0] sc, csq; reg [1:0] mo; reg [2:0] n; reg [7:0] sh;
 always @(posedge clk) begin sc <= {sc[1:0], sclk}; csq <= {csq[1:0], cs_n}; mo <= {mo[0], mosi}; end
 wire up = sc[2:1]==2'b01, act = ~csq[1]; always @(posedge clk) if (rst) begin n<=0; rx<=0; v<=0; sh<=0; end else begin v <= 0; if (!act) n <= 0; else if (up) begin n<=n+1; sh<={sh[6:0], mo[1]}; if (&n) begin rx<={sh[6:0],mo[1]}; v<=1; end end end assign miso = sh[7]; endmodule
//// divmod
module divmod(input clk, input signed [32:0] a, b, input signed [63:0] c, d, input signed [64:0] e, f, input [7:0] x, y, output reg [32:0] o1, o2, output reg [63:0] o3, o4, output reg [64:0] o5, o6, output [7:0] z);
 always @(posedge clk) begin o1<=a/b; o2<=a%b; o3<=c/d; o4<=c%d; o5<=e/f; o6<=e%f; end assign z = $signed(x)/$signed(y); endmodule
//// mulwide
module mulwide(input clk, input signed [31:0] a, b, input signed [40:0] c, input [70:0] d, output reg [63:0] p, output reg [71:0] q, output reg signed [100:0] r, output [140:0] s);
 always @(posedge clk) begin p <= a*b; q <= c*a; r <= $signed(d)*c; end assign s = d*d; endmodule
//// rom_init
module rom_init(input clk, input [3:0] a, output reg [7:0] q); reg [7:0] r [0:15]; integer i; initial for (i=0;i<16;i=i+1) r[i] = i*17+3; always @(posedge clk) q <= r[a]; endmodule
//// ram_init
module ram_init(input clk, input we, input [3:0] a, input [7:0] d, output reg [7:0] q); reg [7:0] r [0:15]; integer i; initial for (i=0;i<16;i=i+1) r[i] = i*17+3; always @(posedge clk) begin if (we) r[a] <= d; q <= r[a]; end endmodule
//// tdpram ca=2,cb=6@1
module tdpram(input ca, cb, wea, web, input [3:0] aa, ab, input [7:0] da, db, output reg [7:0] qa, qb); reg [7:0] m [0:15]; always @(posedge ca) begin if (wea) m[aa] <= da; qa <= m[aa]; end always @(posedge cb) begin if (web) m[ab] <= db; qb <= m[ab]; end endmodule
//// bytewe
module bytewe(input clk, input [3:0] we, input [4:0] a, input [31:0] d, output [31:0] q); reg [31:0] m [0:31]; reg [4:0] ar; integer i; always @(posedge clk) begin for (i=0;i<4;i=i+1) if (we[i]) m[a][8*i +: 8] <= d[8*i +: 8]; ar <= a; end assign q = m[ar]; endmodule
//// arb
module arb #(parameter N=5)(input clk, rst, input [N-1:0] req, output reg [N-1:0] gnt, output reg [$clog2(N)-1:0] idx); reg [N-1:0] mask; wire [N-1:0] mr = req & mask; wire [N-1:0] g0 = mr & (~mr+1), g1 = req & -req; wire [N-1:0] g = |mr ? g0 : g1; integer i;
 always @(posedge clk) if (rst) begin mask <= '1; gnt <= 0; end else begin gnt <= g; if (|req) mask <= ~((g-1)|g); end
 always @* begin idx = 'x; for (i=0;i<N;i=i+1) if (gnt[i]) idx = i; end endmodule
//// structs
package p; typedef enum logic [2:0] {A=1,B=3,C=6} e_t; typedef struct packed { logic v; e_t e; logic [3:0] d; } s_t; typedef union packed { s_t s; logic [7:0] b; } u_t; endpackage
module structs import p::*; (input clk, input rst_n, input s_t i, input [1:0] sel, output s_t o, output u_t u, output e_t n); s_t q [4]; s_t [1:0] pk;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k=0;k<4;k++) q[k] <= '{v:0,e:A,d:'0}; pk <= '0; end else begin q[sel] <= i; pk[sel[0]] <= '{default:'0, d:i.d}; pk[1].v <= i.v; end
 assign o = q[sel ^ 1]; assign u.b = {q[0]} ^ {pk[1]}; assign n = i.e.next; endmodule
//// iface
interface bus #(W=8)(input clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module prod(bus.m b, input rst, input go); always_ff @(posedge b.clk) if (rst) begin b.v<=0; b.d<=0; end else begin if (go) b.v<=1; else if (b.r) b.v<=0; if (b.v&b.r) b.d<=b.d+1; end endmodule
module cons(bus.s b, input rst, input st, output reg [7:0] acc); assign b.r = ~st; always_ff @(posedge b.clk) if (rst) acc<=0; else if (b.v&b.r) acc<=acc+b.d; endmodule
module iface(input clk, rst, go, st, output [7:0] acc, output v); bus #(8) b(clk); prod p0(b, rst, go); cons c0(b, rst, st, acc); assign v = b.v; endmodule

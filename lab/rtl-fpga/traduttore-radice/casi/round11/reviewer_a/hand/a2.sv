//// latch_arr1
module latch_arr1(input clk, input we, input [7:0] d, output [7:0] q); reg [7:0] m [0:1]; always_latch if (clk & we) m[1] = d; always_latch if (clk & ~we) m[0] = d; assign q = m[0] ^ m[1]; endmodule
//// latch_arr2
module latch_arr2(input clk, input we, input a, input [7:0] d, output [7:0] q); reg [7:0] m [0:1]; always_latch if (clk & we) begin if (a) m[1] = d; else m[0] = d; end assign q = m[a]; endmodule
//// latch_arr_gen
module latch_arr_gen(input clk, input [3:0] we, input [1:0] a, input [7:0] d, output [7:0] q); reg [7:0] m [0:3]; for (genvar i=0;i<4;i++) always_latch if (clk & we[i]) m[i] <= d; assign q = m[a]; endmodule
//// latch_arr_all
module latch_arr_all(input clk, input [3:0] we, input [1:0] a, input [7:0] d, output [7:0] q); reg [7:0] m [0:3]; always_latch for (int i=0;i<4;i++) if (clk & we[i]) m[i] = d; assign q = m[a]; endmodule
//// latch_vec_gen
module latch_vec_gen(input clk, input [3:0] we, input [1:0] a, input [7:0] d, output [7:0] q); reg [3:0][7:0] m; for (genvar i=0;i<4;i++) always_latch if (clk & we[i]) m[i] = d; assign q = m[a]; endmodule
//// latch_vec_dyn
module latch_vec_dyn(input clk, input we, input [2:0] a, input d, output [7:0] q); reg [7:0] m; always @* if (we) m[a] = d; assign q = m; endmodule
//// latch_ibex
module latch_ibex(input clk, input rst_n, input [2:0] ra, input [2:0] wa, input we, input [7:0] wd, output [7:0] da);
 logic [7:0] mem [8]; logic [7:0] wq; logic [7:1] e, cl; always_ff @(posedge clk or negedge rst_n) if (!rst_n) wq<='0; else if (we) wq<=wd;
 for (genvar i=1;i<8;i++) begin : g always_latch if (!clk) e[i] = we && wa==i; assign cl[i] = e[i] & clk; always_latch if (cl[i]) mem[i] = wq; end assign mem[0]='0; assign da = mem[ra]; endmodule
//// structs
package p; typedef enum logic [2:0] {A=1,B=3,C=6} e_t; typedef struct packed { logic v; e_t e; logic [3:0] d; } s_t; typedef union packed { s_t s; logic [7:0] b; } u_t; endpackage
module structs import p::*; (input clk, input rst_n, input s_t i, input [1:0] sel, output s_t o, output u_t u, output e_t n); s_t q [4]; s_t [1:0] pk;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k=0;k<4;k++) q[k] <= '{v:0,e:A,d:'0}; pk <= '0; end else begin q[sel] <= i; pk[sel[0]] <= '{v:1,e:B, d:i.d}; pk[1].v <= i.v; end
 assign o = q[sel ^ 1]; assign u.b = {q[0]} ^ {pk[1]}; assign n = i.e.next; endmodule
//// iface
interface bus #(parameter W=8)(input clk); logic v, r; logic [W-1:0] d; modport m(input clk, output v, d, input r); modport s(input clk, v, d, output r); endinterface
module prod(bus.m b, input rst, input go); always_ff @(posedge b.clk) if (rst) begin b.v<=0; b.d<=0; end else begin if (go) b.v<=1; else if (b.r) b.v<=0; if (b.v&b.r) b.d<=b.d+1; end endmodule
module cons(bus.s b, input rst, input st, output reg [7:0] acc); assign b.r = ~st; always_ff @(posedge b.clk) if (rst) acc<=0; else if (b.v&b.r) acc<=acc+b.d; endmodule
module iface(input clk, rst, go, st, output [7:0] acc, output v); bus #(8) b(clk); prod p0(b, rst, go); cons c0(b, rst, st, acc); assign v = b.v; endmodule
//// unpstruct
module unpstruct(input clk, input rst, input [7:0] a, input v, output [7:0] o, output ov); typedef struct { logic v; logic [7:0] d; } s_t; s_t s, n; always_comb begin n = s; if (v) begin n.v = 1; n.d = a; end end always_ff @(posedge clk) if (rst) begin s.v <= 0; s.d <= 0; end else s <= n; assign o = s.d; assign ov = s.v; endmodule
//// gates
module gates(input a, b, c, en, output [7:0] o, output tri t); nand(o[0],a,b,c); nor #1 (o[1],a,b); xnor(o[2],a,b,c); buf(o[3],a); not(o[4],b); bufif1(t,a,en); notif0(t,b,en); assign o[5]=t; wand w; assign w=a; assign w=b; assign o[6]=w; wor x; assign x=b; assign x=c; assign o[7]=x; endmodule
//// udp
primitive mux21(output o, input s, a, b); table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; x 0 0 : 0; x 1 1 : 1; endtable endprimitive
module udp(input s, a, b, output o); mux21 u(o, s, a, b); endmodule
//// udpff
primitive dff_p(output reg q, input c, d); initial q = 0; table (01) 0 : ? : 0; (01) 1 : ? : 1; (0x) 0:0:0; (?0) ? : ? : -; ? (??) : ? : -; endtable endprimitive
module udpff(input clk, d, output q); dff_p u(q, clk, d); endmodule
//// inoutbus
module inoutbus(input clk, input en, input [7:0] d, inout [7:0] b, output reg [7:0] q); assign b = en ? d : 8'bz; always @(posedge clk) q <= b; endmodule
//// intbus
module drv(input en, input [7:0] d, inout [7:0] b); assign b = en ? d : 8'bz; endmodule
module intbus(input clk, input [2:0] en, input [7:0] d, e, output reg [7:0] q); wire [7:0] b; drv d0(en[0], d, b); drv d1(en[1]&~en[0], e, b); drv d2(en[2]&~en[0]&~en[1], d^e, b); always @(posedge clk) q <= b; endmodule
//// clz
module clz(input [31:0] a, output reg [5:0] n, output [5:0] pc, output [31:0] rv); integer i; reg f; always @* begin n = 0; f = 0; for (i=31;i>=0;i=i-1) if (!f) begin if (a[i]) f = 1; else n = n + 1; end end assign pc = $countones(a); assign rv = {<<{a}}; endmodule
//// casezdec
module casezdec(input [31:0] ins, output reg [4:0] op, output reg [31:0] imm); always @* begin op=0; imm=32'bx; casez (ins) 32'b?????????????????????????0110111: begin op=1; imm={ins[31:12],12'b0}; end 32'b?????????????????????????1101111: begin op=2; imm={{12{ins[31]}},ins[19:12],ins[20],ins[30:21],1'b0}; end 32'b?????????????????000?????1100111: op=3; 32'b0000000??????????101?????0010011: op=4; 32'b0100000??????????101?????0010011: op=5; default: op=31; endcase end endmodule
//// packedarr
module packedarr(input clk, input [1:0] i, j, input [3:0] d, output [3:0] o, output reg [2:0][3:0][3:0] m, output [15:0] row); always @(posedge clk) begin if (i<3) m[i][j] <= d; else m[2] <= {4{d}}; m[0][j][1:0] <= d[3:2]; end assign o = m[i][j]; assign row = m[j]; endmodule
//// revrange
module revrange(input clk, input [0:7] a, input [2:0] i, input [15:8] b, output reg [0:3] q, output [3:0] s, output x, output [4:12] y); always @(posedge clk) begin q[i[1:0]] <= a[i]; q[2 +: 2] <= a[i -: 2]; end assign s = b[8+i +: 4]; assign x = b[i+8]; assign y[5 +: 3] = a[1:3]; assign y[8:12]=b[12:8]; assign y[4]=1; endmodule

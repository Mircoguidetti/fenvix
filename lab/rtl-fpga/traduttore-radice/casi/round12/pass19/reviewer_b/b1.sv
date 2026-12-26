//--
interface bus_if #(parameter W = 8)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic fire(); return v & r; endfunction endinterface
module prod(bus_if.m b, input clk, input rst, input [7:0] x); always_ff @(posedge clk or posedge rst) if (rst) begin b.v <= 0; b.d <= 0; end else if (!b.v || b.r) begin b.v <= x[0]; b.d <= x; end endmodule
module cons(bus_if.s b, input clk, input rst, input go, output logic [7:0] sum); assign b.r = go; always_ff @(posedge clk or posedge rst) if (rst) sum <= 0; else if (b.v && b.r) sum <= sum + b.d; endmodule
module t_if1(input clk, input rst, input [7:0] x, input go, output [7:0] sum, output f); bus_if #(8) b(clk); prod p(.b(b), .*); cons c(.b(b), .*); assign f = b.fire(); endmodule
//--
interface ch_if; logic [3:0] d; logic en; endinterface
module leaf(ch_if c, input clk, output logic [3:0] q); always_ff @(posedge clk) if (c.en) q <= c.d; endmodule
module t_ifarr(input clk, input [15:0] d, input [3:0] en, output [15:0] q); ch_if c[4](); logic [3:0] qq [4]; for (genvar i = 0; i < 4; i++) begin assign c[i].d = d[i*4 +: 4]; assign c[i].en = en[i]; assign q[i*4 +: 4] = qq[i]; end leaf l[4] (.c(c), .clk(clk), .q(qq)); endmodule
//--
module t_fifo #(parameter W=8, D=4)(input wclk, input rclk, input rst_n, input we, re, input [W-1:0] din, output logic [W-1:0] dout, output full, empty); // clk: wclk=2,rclk=6@1
 localparam A=$clog2(D); logic [W-1:0] mem[D]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; wire [A:0] wn = wb + (we & ~full), rn = rb + (re & ~empty);
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) {wb, wg, r1, r2} <= '0; else begin wb <= wn; wg <= wn ^ (wn >> 1); {r2, r1} <= {r1, rg}; if (we && !full) mem[wb[A-1:0]] <= din; end
 always_ff @(posedge rclk or negedge rst_n) if (!rst_n) {rb, rg, w1, w2} <= '0; else begin rb <= rn; rg <= rn ^ (rn >> 1); {w2, w1} <= {w1, wg}; if (re && !empty) dout <= mem[rb[A-1:0]]; end
 assign full = wg == {~r2[A:A-1], r2[A-2:0]}, empty = rg == w2; endmodule
//--
module icg(input ck, en, te, output gck); logic l; always_latch if (!ck) l = en | te; assign gck = ck & l; endmodule
module t_icg(input clk, input rst_n, input en, te, input [7:0] d, output logic [7:0] q, r); wire g; icg u(.ck(clk), .en, .te, .gck(g)); always_ff @(posedge g or negedge rst_n) if (!rst_n) q <= 8'h5a; else q <= d ^ {q[6:0], q[7]}; always_ff @(posedge clk) r <= q; endmodule
//--
module t_jtag(input tck, tms, tdi, trst_n, output logic tdo, output [3:0] st, output logic [4:0] ir); // clk: tck=2
 typedef enum logic [3:0] {TLR, RTI, SDS, CDR, SDR, E1D, PDR, E2D, UDR, SIS, CIR, SIR, E1I, PIR, E2I, UIR} s_t; s_t s; logic [4:0] sh; logic [31:0] dr; assign st = s;
 always_ff @(posedge tck, negedge trst_n) if (!trst_n) s <= TLR; else unique case (s) TLR: s <= tms ? TLR : RTI; RTI, UDR, UIR: s <= tms ? SDS : RTI; SDS: s <= tms ? SIS : CDR; CDR, SDR: s <= tms ? E1D : SDR; E1D: s <= tms ? UDR : PDR; PDR: s <= tms ? E2D : PDR; E2D: s <= tms ? UDR : SDR; SIS: s <= tms ? TLR : CIR; CIR, SIR: s <= tms ? E1I : SIR; E1I: s <= tms ? UIR : PIR; PIR: s <= tms ? E2I : PIR; E2I: s <= tms ? UIR : SIR; endcase
 always_ff @(posedge tck) case (s) CIR: sh <= 5'b00001; SIR: sh <= {tdi, sh[4:1]}; CDR: dr <= 32'h1495_11c3; SDR: dr <= {tdi, dr[31:1]}; endcase
 always_ff @(negedge tck, negedge trst_n) if (!trst_n) begin ir <= 1; tdo <= 0; end else begin if (s == UIR) ir <= sh; tdo <= s == SIR ? sh[0] : dr[0]; end endmodule
//--
module t_ddr(input clk, input [3:0] a, b, output [3:0] q, output logic [3:0] x, y); logic [3:0] p, n; always_ff @(posedge clk) p <= a; always_ff @(negedge clk) n <= b; assign q = clk ? p : n; always_ff @(posedge clk) x <= n; always_ff @(negedge clk) y <= p; endmodule
//--
module t_div2(input clk, input rst, input [3:0] d, output logic [3:0] q, output logic c2, c4); always_ff @(posedge clk) if (rst) c2 <= 0; else c2 <= ~c2; always_ff @(posedge c2 or posedge rst) if (rst) c4 <= 0; else c4 <= ~c4; always_ff @(posedge c4 or posedge rst) if (rst) q <= 0; else q <= q + d; endmodule
//--
package p_pkg; typedef struct packed { logic [2:0] op; logic [4:0] rd, rs; logic signed [7:0] imm; } ins_t; function automatic logic signed [15:0] sx(ins_t i); return 16'(i.imm); endfunction parameter int T[4] = '{1, 3, 7, 11}; localparam ins_t NOP = '{op: 0, default: '1}; endpackage
module t_cpu import p_pkg::*; (input clk, rst, input ins_t in, output logic [15:0] acc, output logic z, n); logic [15:0] rf[32]; ins_t i; wire [15:0] a = rf[i.rs]; logic [15:0] r;
 always_comb begin r = a; unique case (i.op) 0: r = a + sx(i); 1: r = a - sx(i); 2: r = $signed(a) >>> i.imm[3:0]; 3: r = a * T[i.imm[1:0]]; 4: r = {<<{a}}; 5: r = {<<8{a}}; 6: r = ($signed(a) < i.imm) ? 1 : 0; 7: r = i; endcase end
 always_ff @(posedge clk) begin i <= rst ? NOP : in; if (rst) begin acc <= 0; {z, n} <= 0; end else begin rf[i.rd] <= r; acc <= r; z <= r == 0; n <= r[15]; end end endmodule
//--
module udp_mux(output y, input a, b, s); mux_u u(y, a, b, s); endmodule
primitive mux_u(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 ? : 0; 1 1 ? : 1; endtable endprimitive
module t_gates(input clk, input [3:0] a, b, input s, output [3:0] y, z, output c); udp_mux u[3:0] (y, a, b, s); nand g[3:0] (z, a, b); wire [2:0] w; and (w[0], a[0], b[0]), (w[1], a[1], b[1], a[2]); xnor (w[2], a[3], b[3], s); or #1 (c, w[0], w[1], w[2]); endmodule
//--
module t_nest(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] k; module inner(input [7:0] q, output [7:0] r); assign r = q + k; endmodule always_ff @(posedge clk) k <= a; inner i(.q(a), .r(y)); always_comb begin : blk logic [7:0] t; t = k; z = blk.t ^ 8'h3; end endmodule
//--
module sub_h(input clk, input [3:0] d); logic [3:0] q; always_ff @(posedge clk) q <= d; endmodule
module t_hier(input clk, input [15:0] d, output logic [15:0] y); for (genvar g = 0; g < 4; g++) begin : gg sub_h s(.clk, .d(d[g*4 +: 4])); end assign y = {gg[3].s.q, gg[2].s.q, gg[1].s.q, gg[0].s.q ^ t_hier.gg[1].s.q}; endmodule
//--
module t_let(input clk, input [7:0] a, b, output [7:0] y, output [8:0] z); let mx(p, q) = p > q ? p : q; let sm(p, q = 8'd3) = p + q; assign y = mx(a, b); assign z = sm(a) + sm(b, a); endmodule
//--
module t_task(input clk, input rst, input [7:0] a, output logic [7:0] x, y); task automatic upd(input [7:0] i, output [7:0] o, inout [7:0] io); o = i + io; io = io ^ i; endtask logic [7:0] s; always_ff @(posedge clk) if (rst) begin s <= 1; x <= 0; end else begin logic [7:0] t, u; t = s; upd(a, u, t); s <= t; x <= u; end assign y = s; endmodule
//--
module t_dowhile(input clk, input [7:0] a, output logic [3:0] n, output logic [7:0] g); always_comb begin int i; i = 0; n = 0; do begin n += a[i]; i++; end while (i < 8); g = a; for (int k = 0; k < 4; k++) g = (g >> 1) ^ (g[0] ? 8'h8c : 8'h0); end endmodule

// deep hierarchy with parameters, generate case, interface with functions, hierarchical refs, bind, array of instances w/ ports slices
package cfgp;
  typedef struct packed { int unsigned rows; int unsigned cols; bit has_sat; int unsigned aw; } cfg_t;
  localparam cfg_t SMALL = '{rows: 2, cols: 3, has_sat: 1'b0, aw: 20};
  localparam cfg_t BIG = '{rows: 4, cols: 4, has_sat: 1'b1, aw: 18};
  function automatic int unsigned total(cfg_t c); return c.rows * c.cols; endfunction
  typedef enum int { FLOP, RAM } style_e;
endpackage
interface stream_if #(parameter type T = logic [7:0]) (input logic clk, input logic rst_n);
  T data; logic valid, ready, last;
  modport src (output data, valid, last, input ready, clk, rst_n, import fire);
  modport snk (input data, valid, last, clk, rst_n, output ready, import fire);
  function automatic logic fire(); return valid & ready; endfunction
endinterface
module skid #(parameter type T = logic [7:0]) (stream_if.snk i, stream_if.src o);
  T d_q; logic l_q, full;
  assign i.ready = ~full; assign o.valid = i.valid | full; assign o.data = full ? d_q : i.data; assign o.last = full ? l_q : i.last;
  always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) full <= 1'b0; else if (full) full <= ~o.ready; else full <= i.valid & ~o.ready;
  always_ff @(posedge i.clk) if (!full && i.valid) begin d_q <= i.data; l_q <= i.last; end
endmodule
module mac #(parameter int AW = 20, parameter bit SAT = 0) (input logic clk, rst_n, clr, en, input logic signed [7:0] a, b, output logic signed [AW-1:0] acc, output logic ovf);
  logic signed [15:0] m; logic signed [AW:0] s; assign m = a * b; assign s = acc + m;
  if (SAT) begin : g_sat
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= '0; ovf <= 0; end else if (clr) begin acc <= '0; ovf <= 0; end else if (en) begin
      if (s[AW] != s[AW-1]) begin acc <= {s[AW], {(AW-1){~s[AW]}}}; ovf <= 1'b1; end else acc <= s[AW-1:0]; end
  end else begin : g_wrap
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= '0; else if (clr) acc <= '0; else if (en) acc <= AW'(s); assign ovf = 1'b0;
  end
endmodule
module cluster import cfgp::*; #(parameter cfg_t C = SMALL, parameter style_e ST = FLOP) (input logic clk, rst_n, stream_if.snk in, output logic [C.rows-1:0][C.cols-1:0][C.aw-1:0] acc, output logic [total(C)-1:0] ovf, input logic clr);
  logic [C.rows-1:0][7:0] ra; logic [C.cols-1:0][7:0] ca; logic go; assign in.ready = 1'b1;
  always_ff @(posedge clk) begin go <= in.fire(); if (in.valid) begin for (int r = 0; r < C.rows; r++) ra[r] <= in.data[8*r +: 8]; for (int c = 0; c < C.cols; c++) ca[c] <= in.data[8*(C.rows+c) +: 8]; end end
  for (genvar r = 0; r < C.rows; r++) begin : gr
    mac #(.AW(C.aw), .SAT(C.has_sat)) u [C.cols-1:0] (.clk, .rst_n, .clr, .en(go), .a(ra[r]), .b(ca), .acc(acc[r]), .ovf(ovf[r*C.cols +: C.cols]));
  end
  case (ST) FLOP: begin : s logic [7:0] tag; always_ff @(posedge clk) tag <= ra[0]; end RAM: begin : s logic [7:0] tag; always_comb tag = ra[1]; end endcase
endmodule
module spy (input logic clk, input logic [7:0] t, output logic [7:0] cap); always_ff @(posedge clk) cap <= cap + t; endmodule
module hier import cfgp::*; (input logic clk, rst_n, clr, v, l, input logic [63:0] d, output logic r, output logic [1:0][2:0][19:0] a0, output logic [3:0][3:0][17:0] a1, output logic [5:0] o0, output logic [15:0] o1, output logic [7:0] t0, t1);
  typedef logic [63:0] w_t; stream_if #(w_t) s [2:0] (.clk, .rst_n);
  assign s[0].data = d, s[0].valid = v, s[0].last = l; assign r = s[0].ready; assign s[2].ready = 1'b1;
  skid #(w_t) k0 (.i(s[0]), .o(s[1])); 
  stream_if #(w_t) f [2] (clk, rst_n);
  for (genvar i = 0; i < 2; i++) begin : fan assign f[i].data = s[1].data, f[i].valid = s[1].valid & (s[1].last == i), f[i].last = s[1].last; end
  assign s[1].ready = f[0].ready & f[1].ready & ~clr; assign s[2].valid = 0, s[2].data = '0, s[2].last = 0;
  cluster #(SMALL) c0 (.clk, .rst_n, .in(f[0]), .acc(a0), .ovf(o0), .clr); cluster #(.C(BIG), .ST(RAM)) c1 (.clk, .rst_n, .in(f[1]), .acc(a1), .ovf(o1), .clr);
  assign t0 = c0.s.tag; logic [7:0] cp; assign t1 = c1.s.tag ^ c1.sp.cap;
endmodule
bind cluster spy sp (.clk(clk), .t(ra[0]), .cap());

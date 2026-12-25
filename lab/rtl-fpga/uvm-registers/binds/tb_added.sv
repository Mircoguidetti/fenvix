// binds to modules written in rare ways, and binds that read what another bind has added
macromodule old_word(input clk, input [7:0] x); in_macromodule: assert property (@(posedge clk) x != 8'h12); endmodule
module \rare-1 (input clk, input [7:0] x); in_escaped: assert property (@(posedge clk) x != 8'h12); endmodule
module with_timing(input clk, input [7:0] x);
`ifdef VERILATOR_TIMING
  in_timing: assert property (@(posedge clk) x != 8'h12);
`endif
endmodule
module counter #(parameter LIMIT = 9) (input clk, input [7:0] x); int n = 0; always @(posedge clk) if (x != 0) n <= n + 1; endmodule
module watch(input clk); on_counter: assert property (@(posedge clk) k.n < 3); endmodule
module again(input clk); on_watch: assert property (@(posedge clk) w.clk !== 1'bx); endmodule
bind chip from_library l(.clk(clk), .x(a));
bind chip old_word o(.clk(clk), .x(a));
bind chip \rare-1 e(.clk(clk), .x(a));
bind chip with_timing t(.clk(clk), .x(a));
bind chip counter k(.clk(clk), .x(a));
bind chip watch w(.clk(clk));
bind chip again g(.clk(clk));
`define LIM k.LIMIT
module limit(input clk, input [7:0] x); on_limit: assert property (@(posedge clk) x < `LIM); endmodule
bind chip limit v(.clk(clk), .x(q));
// a checker with more in it for the chip with STEP = 2
module wide(input clk, input [15:0] x); only_wide: assert property (@(posedge clk) x != 16'h12); endmodule
module sized #(parameter W = 1) (input clk, input [W-1:0] x);
  in_all: assert property (@(posedge clk) x !== 'x);
  if (W > 8) begin : g wide w(clk, x); end
endmodule
bind chip sized #(.W(8 * STEP)) z(.clk(clk), .x({STEP{q}}));
// an assertion in a function, a bench with virtual interfaces: the instance of `inner_if` goes, the class stays
package checks; function automatic void look(input [7:0] x); in_function: assert (x != 8'h12); endfunction endpackage
module calls(input clk, input [7:0] x); always @(posedge clk) checks::look(x); endmodule
bind chip calls f(.clk(clk), .x(a));
interface port_if(input clk, input [7:0] x); on_port: assert property (@(posedge clk) x != 8'h12); endinterface
interface inner_if(input clk, input [7:0] x); on_inner: assert property (@(posedge clk) x != 8'h12); endinterface
package env; class driver; virtual interface port_if vif; virtual inner_if other; function void f(); if (other != null) $display("%h", other.x); endfunction endclass endpackage
bind chip port_if i(.clk(clk), .x(q));
bind chip inner_if j(.clk(clk), .x(a));
module alone; in_sub: assert property (@(posedge tb.clk) tb.d != 8'h12); endmodule
bind sub alone s();
module star(input clk, input [7:0] seen_q); on_star: assert property (@(posedge clk) seen_q != 8'h12); endmodule
bind chip star star(.*, .seen_q(q));       // the chip has no port `seen_q`, and does not need it
module tb; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even;
  wire [7:0] q2, y2; wire even2;
  chip dut(clk, rst, d, q, y, even); chip #(2) dut2(clk, rst, d, q2, y2, even2);
  counter k(1'b0, 8'h0);       // without the bind `k`, the name `k.n` reaches this one
  watch w(1'b0);
  env::driver x = new;
  initial begin x.vif = dut.i; x.f(); end
`ifdef USES
  initial x.other = dut.j;
`endif
endmodule

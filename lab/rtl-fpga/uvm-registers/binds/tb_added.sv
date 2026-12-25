// binds to modules written in rare ways, and binds that read what another bind has added
macromodule old_word(input clk, input [7:0] x); in_macromodule: assert property (@(posedge clk) x != 8'h12); endmodule
module \rare-1 (input clk, input [7:0] x); in_escaped: assert property (@(posedge clk) x != 8'h12); endmodule
module with_timing(input clk, input [7:0] x);
`ifdef VERILATOR_TIMING
  in_timing: assert property (@(posedge clk) x != 8'h12);
`endif
endmodule
module counter(input clk, input [7:0] x); int n = 0; always @(posedge clk) if (x != 0) n <= n + 1; endmodule
module watch(input clk); on_counter: assert property (@(posedge clk) k.n < 3); endmodule
module again(input clk); on_watch: assert property (@(posedge clk) w.clk !== 1'bx); endmodule
bind chip from_library l(.clk(clk), .x(a));
bind chip old_word o(.clk(clk), .x(a));
bind chip \rare-1 e(.clk(clk), .x(a));
bind chip with_timing t(.clk(clk), .x(a));
bind chip counter k(.clk(clk), .x(a));
bind chip watch w(.clk(clk));
bind chip again g(.clk(clk));
module tb; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even;
  chip dut(clk, rst, d, q, y, even);
  counter k(1'b0, 8'h0);       // without the bind `k`, the name `k.n` reaches this one
  watch w(1'b0);
endmodule

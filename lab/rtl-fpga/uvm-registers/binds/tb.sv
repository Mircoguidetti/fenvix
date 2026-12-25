// U4: every way to bind an assertion to a chip (list_binds.py). The ones on the ports pass or fail as with the chip; the others
// must all be in the list. With STILL the bench also reads inside the chip.
module on_ports(input clk, input rst, input [7:0] d, input [7:0] q);
  passes: assert property (@(posedge clk) disable iff (rst) $past(rst) || $past(rst, 2) || q == 8'($past(d, 2) + 1) || q == 0) else $display("%0t %m passes fails", $time);
  fails: assert property (@(posedge clk) disable iff (rst) q != 8'h12) else $display("%0t %m q is 12", $time);
  seen: cover property (@(posedge clk) q == 8'h23) $display("%0t %m q is 23", $time);
  always @(negedge clk) now: assert (q !== 8'h34) else $display("%0t %m q is 34", $time);
  held: assert property (@(posedge clk) disable iff (rst) d == 8'h11 |-> ##2 q == 8'h12) else $display("%0t %m held fails", $time);
  late: assert property (@(posedge clk) disable iff (rst) d == 8'h55 |=> q == 8'h56) else $display("%0t %m late fails", $time);
endmodule
module on_logic #(parameter W = 1) (input clk, input [W-1:0] y, input even);      // y and even are not registers
  comb: assert property (@(negedge clk) even || y[3:0] != 4'h6) else $display("%0t %m even %b y %h", $time, even, y);
  final $display("%m W %0d", W);
endmodule
module a__check(input clk, input [7:0] q); only__ports: assert property (@(posedge clk) q != 8'h12) else $display("%0t %m", $time); endmodule
package helps; function automatic logic odd(input [7:0] x); return ^x; endfunction endpackage
package alone; class sized #(int W = 1); static function logic low(input [W-1:0] x); return x < 9; endfunction endclass endpackage
module calls(input clk, input [7:0] x); parity: assert property (@(posedge clk) helps::odd(x) || alone::sized#(8)::low(x) || x != 8'h12); endmodule
module looks(input clk, input [7:0] x); inner: assert property (@(posedge clk) x != 8'h12) else $display("%0t x", $time); endmodule
module upward(input clk); up: assert property (@(posedge clk) chip.a != 8'h13) else $display("%0t up", $time); endmodule
module limit #(parameter LIM = 1) (input clk, input [7:0] q); below: assert property (@(posedge clk) q <= LIM); endmodule
module star_limit #(parameter MAX = 8'h12) (input clk, input [7:0] q); under: assert property (@(posedge clk) q != MAX) else $display("%0t %m", $time); endmodule
module TOP_named(input clk, input [7:0] TOP); never: assert property (@(posedge clk) TOP == 8'hff); endmodule
`define CHECK(NAME, WHAT) NAME: assert property (@(posedge clk) WHAT)
module labels(input clk, input [7:0] q, input [1:0] v); `CHECK(by_macro, q != 8'(v));
  plain: assert property (@(posedge clk) v == 2); endmodule
package chosen; localparam HIGH = 255; endpackage
module nothing; quiet: assert final (1); endmodule
module holds(input clk, input [7:0] q); looks one(.clk(clk), .x(q)); upward again(clk); endmodule
`define MACRO_BIND bind chip on_ports from_macro(.clk(clk), .rst(rst), .d(d), .q(q))
bind chip on_ports by_name(.clk(clk), .rst(rst), .d(d), .q(q));
bind chip on_ports by_star(.*);
bind chip on_ports turned(.clk(clk), .rst(rst), .d(d), .q(q ^ 8'h01));
bind chip on_logic #(.W(8)) logic_out(.clk, .y, .even);
bind chip nothing no_ports();
bind sub nothing no_ports_sub();
bind chip limit #(.LIM(chosen::HIGH)) from_package(.clk(clk), .q(q));
bind chip on_ports pair_one(.*), pair_two(.clk(clk), .rst(rst), .d(d), .q(q));
bind chip a__check many [1:0] (.clk(clk), .q({q, d}));
bind chip star_limit star_parameter(.*), \an.escaped (.*);
/* bind chip on_ports commented(.*); */
// from here on all of them look inside the chip
bind chip calls only_caller(.clk(clk), .x(a));
bind chip looks a_register(.clk(clk), .x(a));
bind chip looks #() mixed(clk, q ^ a);
bind sub looks sub_port(.clk(clk), .x(r));
bind chip upward by_path(clk);
bind chip holds deeper(.clk(clk), .q(q));
bind chip limit #(.LIM(TOP)) a_constant(.clk(clk), .q(q));
bind chip limit #(.LIM(8'hff)) after_colon(.clk(clk), .q(rst ?8'h01:TOP));
bind chip labels a_label(.clk(clk), .q(q), .v(RUN));
bind chip TOP_named star_constant(.*);
bind chip looks first(.clk(clk), .x(q)), second(.clk(clk),
  .x(u.r));
`ifdef WITH_MACRO
`MACRO_BIND;
`endif
module chosen_by #(parameter IN = 0) (input clk, input [7:0] q);
  if (IN) bind chip looks conditional(.clk(clk), .x(a));
  after_it: assert property (@(posedge clk) q != 8'h23) else $display("%0t after_it", $time); endmodule
module tb; reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q, y; wire even; integer n;
  chip dut(clk, rst, d, q, y, even);
  chosen_by #(.IN(1)) with_it(clk, q); chosen_by without_it(clk, q);
  always #5 clk = ~clk;
  initial begin
    #22 rst = 0;
    for (n = 0; n < 60; n = n + 1) begin @(negedge clk) d <= n < 30 ? d + 8'h11 : d * 5 + 8'h11; if (n == 40) rst <= 1; if (n == 43) rst <= 0; end
`ifdef STILL
    $display("%h %0d", dut.a, $bits(dut.st));
`endif
    $display("end %h %h %b", q, y, even); $finish;
  end
endmodule
